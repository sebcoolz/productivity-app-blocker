//
//  DayColumnTimeBlockView.swift
//  TaskManager
//

import SwiftUI

struct TimeBlockView: View {
    @Bindable var taskManager: TaskManager
    
    //perhaps change this to let since I genuinely don't think we have to change this in this or any child view of course.
    @State var selectedDate: Date
    @Binding var sheetTask: Task? //Measures the task for which the sheet will be shown for.
    let isCompact: Bool
        
    var body: some View {
        
        let spaceName = "TimelineColumn-\(selectedDate.timeIntervalSince1970)"
        
        ZStack(alignment: .topLeading) {
            hourGridLines()
                .contentShape(Rectangle())
                .onTapGesture { location in
                    if taskManager.editingTask != nil {
                        taskManager.editingTask = nil
                    } else {
                        createNewTask(atY: location.y)
                    }
                }
            
            // 2. All Scheduled Tasks for `selectedDate`
            ForEach(taskManager.scheduledTasks(on: selectedDate)) { task in
                VStack {
                    
                    if taskManager.editingTask?.id == task.id {
                        editableTaskBlock(minuteBounds: minuteBounds(for: task), busy: taskManager.busyRanges(on: selectedDate, excluding: task), task: task, sheetTask: $sheetTask, selectedDate: selectedDate, spaceName: spaceName)
                    } else {
                        staticTaskBlock(minuteBounds: minuteBounds(for: task), editingTask: $taskManager.editingTask, task: task)
                    }
                }
            }
            
            // Red Current-Time Line (only shown on Today)
            if taskManager.isToday(selectedDate) {
                currentTimeIndicator(currentMinuteOfDay: taskManager.currentMinuteOfDay())
            }
        }
        .coordinateSpace(name: spaceName)
        .frame(height: CalendarContentView.constants.hourHeight * 25)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .trailing) {
            if isCompact {
                //Not sure if this will be a vertical bar tho. Hopefully is.
                Rectangle()
                    .fill(Color.secondary.opacity(0.25))
                    .frame(width: 1) // Stretches vertically across the full column height!
                //Divider()
            }
        }
    }
    
    
    // MARK: - Tap Empty Space -> Create 5-Minute Task
    private func createNewTask(atY y: CGFloat) {
        let totalHeight = CalendarContentView.constants.hourHeight * 24
        let clampedY = min(max(y, 0), totalHeight)
        let rawMinutes = Double(clampedY / totalHeight) * 1440
        let tappedStart = min(Double((Int(rawMinutes) / Int(TaskManager.step)) * Int(TaskManager.step)), (1440 - TaskManager.step)) //1435)
        let tappedEnd = tappedStart + TaskManager.step //DayTimeBlockView.constants.step
        
        // Uses your existing TaskManager busyRanges function!
        let busy = taskManager.busyRanges(on: selectedDate)
        let overlaps = busy.contains { range in
            tappedStart < range.upperBound && tappedEnd > range.lowerBound
        }
        guard !overlaps else { return }
        
        let startOfDay = TaskManager.calendar.startOfDay(for: selectedDate)
        let startDate = TaskManager.calendar.date(byAdding: .minute, value: Int(tappedStart), to: startOfDay)
        let endDate = TaskManager.calendar.date(byAdding: .minute, value: Int(tappedEnd), to: startOfDay)
        
        let newTask = Task(
            title: "New Task",
            startDate: startDate,
            endDate: endDate
        )
        taskManager.tasks.append(newTask)
        taskManager.editingTask = newTask
    }
    
    
    // MARK: - Helpers
    private func minuteBounds(for task: Task) -> (Double, Double)? {
        guard let start = task.startDate, let end = task.endDate, end > start else { return nil }
        let startOfDay = TaskManager.calendar.startOfDay(for: selectedDate)
        let rawStart = TaskManager.calendar.dateComponents([.minute], from: startOfDay, to: start).minute ?? 0
        let rawEnd = TaskManager.calendar.dateComponents([.minute], from: startOfDay, to: end).minute ?? 0
        
        let startMins = Double(min(max(0, (rawStart / Int(TaskManager.step)) * Int(TaskManager.step)), (1440 - Int(TaskManager.step))))//1435))
        let endMins = max(Double(min(1440, (rawEnd / Int(TaskManager.step)) * Int(TaskManager.step))), (startMins + TaskManager.step))
        return (startMins, endMins)
    }
    
}


/*
#Preview {
    DayColumnTimeBlockView()
}*/
