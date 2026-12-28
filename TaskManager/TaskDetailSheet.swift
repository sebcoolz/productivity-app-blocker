//
//  TaskDetailSheet.swift
//  TaskManager
//

import SwiftUI

struct TaskDetailSheet: View {
    var task: Task
    var taskManager: TaskManager
    
    //Unlocks the ability to use the dismiss() function
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var descriptionText: String
    @State private var isCompleted: Bool
    @State private var hasDateTime: Bool
    @State private var startDate: Date
    @State private var endDate: Date

    // Expandable rows & delete confirmation state
    //For all the sheet booleans.
    @State private var showDatePicker: Bool = false
    @State private var showTimePicker: Bool = true
    @State private var showDeleteConfirmation: Bool = false
        @State private var showDiscardConfirmation: Bool = false
    
    private var hasUnsavedChanges: Bool {
        let originalDesc = task.description ?? ""
        let originalHasDateTime = (task.startDate != nil && task.endDate != nil)
        return title != task.title ||
        descriptionText != originalDesc ||
        isCompleted != task.isCompleted ||
        hasDateTime != originalHasDateTime ||
        (hasDateTime && (startDate != task.startDate || endDate != task.endDate))
    }
    
    
    private var hasTimeOverlap: Bool {
        guard hasDateTime else { return false }

        let startOfDay = TaskManager.calendar.startOfDay(for: startDate)
        let rawStart = TaskManager.calendar.dateComponents([.minute], from: startOfDay, to: startDate).minute ?? 0
        let rawEnd = TaskManager.calendar.dateComponents([.minute], from: startOfDay, to: endDate).minute ?? 0

        let proposedStart = Double(max(0, rawStart))
        let proposedEnd = Double(min(1440, rawEnd))

        let busy = taskManager.busyRanges(on: startDate, excluding: task)
        return busy.contains { range in
            proposedStart < range.upperBound && proposedEnd > range.lowerBound
        }
    }
    

    init(task: Task, taskManager: TaskManager) {
        self.task = task
        self.taskManager = taskManager

        let defaultStart = task.startDate ?? TaskManager.calendar.date(bySettingHour: 9, minute: 0, second: 0, of: .now) ?? .now
        let defaultEnd = task.endDate ?? TaskManager.calendar.date(byAdding: .minute, value: 30, to: defaultStart) ?? defaultStart
        _title = State(initialValue: task.title)
        _descriptionText = State(initialValue: task.description ?? "")
        _isCompleted = State(initialValue: task.isCompleted)
        _hasDateTime = State(initialValue: task.startDate != nil && task.endDate != nil)
        _startDate = State(initialValue: defaultStart)
        _endDate = State(initialValue: defaultEnd)
    }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: - Card 1: Title, Description & Completion Checkbox
                TaskNonTimeDetails(title: $title, descriptionText: $descriptionText, isCompleted: $isCompleted)

                // MARK: - Card 2: Single-Toggle Date & Time Section
                Section {
                    //1st Part Section.
                    TaskDetailsDateTimeToggle(startDate: startDate, hasDateTime: $hasDateTime)
                    
                    //Includes both Row A and Row B.
                    //So basically, whenever the Date and Time is enabled, you always need to be checking I suppose and put that text if so.
                    if hasDateTime {
                        // Row A: Date Selector (Tap to expand inline calendar)
                        TaskDetailsDateButton(startDate: startDate, showDatePicker: $showDatePicker, showTimePicker: $showTimePicker)

                        if showDatePicker {
                            DatePicker(
                                "Select Date",
                                selection: $startDate,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.graphical)
                            .onChange(of: startDate) { oldDate, newDate in
                                syncEndDateDay(from: oldDate, to: newDate)
                            }
                        }

                        
                        // Row B: Time Interval Selector (Tap to expand 5-minute time controls)
                        TaskDetailsTimeButton(startDate: startDate, endDate: endDate, showDatePicker: $showDatePicker, showTimePicker: $showTimePicker)

                        if showTimePicker {
                            VStack(alignment: .leading, spacing: 12) {
                                // Reuses your 5-minute DayRangeSlider right inside the expanded Time section!
                                DayRangeSlider(
                                    startMinutes: startMinutesBinding,
                                    endMinutes: endMinutesBinding,
                                    busyRanges: taskManager.busyRanges(on: startDate, excluding: task)
                                )
                                .padding(.vertical, 6)
                            }
                        }
                        
                        //So anytime "Date & Time" is enabled, you can check this part.
                        if hasTimeOverlap {
                            HStack(spacing: 10) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.red)
                                Text("This time overlaps with another scheduled task on this day. Adjust the date or time before saving.")
                                    .font(.caption)
                                    .foregroundStyle(.red)
                            }
                            .padding(.vertical, 4)
                        }

                    }
                } header: {
                    Text("Date & Time")
                }
            }
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Left: Cancel (X) -> Shows "Discard Changes" popover if edited
                ToolbarItem(placement: .cancellationAction) {
                    TaskDetailDiscardChanges(showDiscardConfirmation: $showDiscardConfirmation, hasUnsavedChanges: hasUnsavedChanges)
                }

                // Right: Delete (Trash with confirmation popover) + Save (Blue Checkmark)
                ToolbarItemGroup(placement: .confirmationAction) {
                    
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(.red)
                    }
                    .confirmationDialog(
                        "Are you sure you want to delete this task?",
                        isPresented: $showDeleteConfirmation,
                        titleVisibility: .visible
                    ) {
                        Button("Delete Task", role: .destructive) {
                            deleteTask()
                        }
                        Button("Cancel", role: .cancel) {}
                    }

                    Button {
                        saveChanges()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.body.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(6)
                            .background(Circle().fill(Color.accentColor))
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || hasTimeOverlap)
                }
            }
        }
    }

    // MARK: - Bindings for Your 5-Minute DayRangeSlider
    private var startMinutesBinding: Binding<Double> {
        Binding(
            get: { task.dateToMinutes(time: startDate) },
            set: { newStart in
                startDate = task.minutesToDate(anchorDate: startDate, minutes: newStart)
                if endDate <= startDate {
                    endDate = TaskManager.calendar.date(byAdding: .minute, value: Int(TaskManager.step), to: startDate) ?? startDate
                }
            }
        )
    }

    private var endMinutesBinding: Binding<Double> {
        Binding(
            get: {
                let startMins = task.dateToMinutes(time: startDate)
                let endMins = task.dateToMinutes(time: endDate)
                return (endDate > startDate && endMins <= startMins) ? 1440 : endMins
            },
            set: { newEnd in
                endDate = task.minutesToDate(anchorDate: startDate, minutes: newEnd)
            }
        )
    }

    private func syncEndDateDay(from oldDate: Date, to newDate: Date) {
        let startMins = task.dateToMinutes(time: startDate)
        let endMins = task.dateToMinutes(time: endDate)
        let resolvedEndMins = (endDate > oldDate && endMins <= startMins) ? 1440 : endMins
        endDate = task.minutesToDate(anchorDate: newDate, minutes: resolvedEndMins)
    }

    // MARK: - Toolbar Actions
    private func saveChanges() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        task.title = trimmed.isEmpty ? "Untitled" : trimmed
        task.description = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : descriptionText
        task.isCompleted = isCompleted

        if hasDateTime {
            task.startDate = startDate
            task.endDate = endDate
        } else {
            task.startDate = nil
            task.endDate = nil
        }
        dismiss()
    }

    private func deleteTask() {
        taskManager.tasks.removeAll { $0.id == task.id }
        if taskManager.editingTask?.id == task.id {
            taskManager.editingTask = nil
        }
        dismiss()
    }
}


struct TaskDetailsDateTimeToggle : View {
    
    let startDate : Date
    @Binding var hasDateTime : Bool
    
    var body : some View {
        Toggle(isOn: $hasDateTime.animation()) {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Date & Time")
                    if hasDateTime {
                        Text(startDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(Color.accentColor)
                    }
                }
            } icon: {
                Image(systemName: "calendar.badge.clock")
                    .foregroundStyle(.white)
                    .padding(6)
                    .background(RoundedRectangle(cornerRadius: 7).fill(Color.red))
            }
        }
        .tint(.green)
    }
}

struct TaskDetailDiscardChanges : View {
    
    @Environment(\.dismiss) var dismiss
    
    @Binding var showDiscardConfirmation : Bool
    let hasUnsavedChanges : Bool
    
    var body : some View {
        // Left: Cancel (X) -> Shows "Discard Changes" popover if edited
        Button {
            if hasUnsavedChanges {
                showDiscardConfirmation = true
            } else {
                dismiss()
            }
        } label: {
            Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .confirmationDialog(
            "Discard Changes",
            isPresented: $showDiscardConfirmation,
            titleVisibility: .hidden
        ) {
            //Again, using the roles feature here.
            Button("Discard Changes", role: .destructive) {
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}


struct TaskDetailsDateButton : View {
    
    let startDate: Date
    
    @Binding var showDatePicker: Bool
    @Binding var showTimePicker: Bool
    
    var body : some View {
        Button {
            withAnimation {
                showDatePicker.toggle()
                if showDatePicker { showTimePicker = false }
            }
        } label: {
            HStack {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Date")
                            .foregroundStyle(.primary)
                        Text(startDate.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                            .font(.caption)
                            .foregroundStyle(Color.accentColor)
                    }
                } icon: {
                    Image(systemName: "calendar")
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(RoundedRectangle(cornerRadius: 7).fill(Color.red))
                }
                Spacer()
            }
        }
    }
}


struct TaskDetailsTimeButton : View {
    
    let startDate : Date
    let endDate : Date
    
    @Binding var showDatePicker: Bool
    @Binding var showTimePicker: Bool
    
    var body : some View {
        Button {
            withAnimation {
                showTimePicker.toggle()
                if showTimePicker { showDatePicker = false }
            }
        } label: {
            HStack {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Time")
                            .foregroundStyle(.primary)
                        Text("\(startDate.formatted(date: .omitted, time: .shortened)) – \(endDate.formatted(date: .omitted, time: .shortened))")
                            .font(.caption)
                            .foregroundStyle(Color.accentColor)
                    }
                } icon: {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(RoundedRectangle(cornerRadius: 7).fill(Color.blue))
                }
                Spacer()
            }
        }
    }
    
    
}



struct TaskNonTimeDetails : View {
    
    @Binding var title: String
    @Binding var descriptionText: String
    @Binding var isCompleted: Bool
    
    var body : some View {
        Section {
            HStack(spacing: 12) {
                Button {
                    isCompleted.toggle()
                } label: {
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isCompleted ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain)

                TextField("Title", text: $title)
                    .font(.body)
            }

            TextField("Description", text: $descriptionText, axis: .vertical)
                .lineLimit(2...5)
                .foregroundStyle(.secondary)
        }
    }
}


#Preview {
    TaskDetailSheet(task: Task(), taskManager: TaskManager())
}

