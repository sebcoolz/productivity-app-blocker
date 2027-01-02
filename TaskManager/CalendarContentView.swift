//
//  CalendarContentView.swift
//  TaskManager
//

import SwiftUI

//I want to actually keep the enum here for now.
enum CalendarViewMode: String, CaseIterable {
    case day = "Day"
    case week = "Week"
    case month = "Month"
}

struct CalendarContentView: View {
    
    var taskManager: TaskManager
    @State private var selectedDate: Date = .now
    @State private var viewMode: CalendarViewMode = .week
    @State private var sheetTask: Task? = nil
    
    struct constants {
        static let hourHeight: CGFloat = 60
        static let handleHitSize: CGFloat = 24
    }
    
    var body: some View {
        let weekDays = taskManager.daysInWeek(containing: selectedDate)
        
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                headerBar
                Divider()
                
                if (viewMode == .day || viewMode == .week) {
                    TimeLineHeaderBar(selectedDate: $selectedDate, weekDays: weekDays, allowDaySelection: (viewMode == .day))
                }
                
                switch viewMode {
                case .day:
                    
                    DayTimelineView(taskManager: taskManager, selectedDate: selectedDate, sheetTask: $sheetTask, isCompact: false)
                case .week:
                    WeekTimelineView(taskManager: taskManager, selectedDate: selectedDate, sheetTask: $sheetTask, isCompact: true)
                    
                case .month:
                    MonthTimelineView(
                        taskManager: taskManager,
                        selectedDate: selectedDate,
                        onSelectDay: { tappedDay in
                            selectedDate = tappedDay
                            withAnimation { viewMode = .day }
                        }
                    )
                }
            }
            
            // Floating Bottom-Right Switcher Pill
            HStack(spacing: 16) {
                Menu {
                    Picker("View Mode", selection: $viewMode) {
                        Label("Day", systemImage: "calendar.day.timeline.left").tag(CalendarViewMode.day)
                        Label("Week", systemImage: "calendar").tag(CalendarViewMode.week)
                        Label("Month", systemImage: "calendar.circle").tag(CalendarViewMode.month)
                    }
                    .onChange(of: viewMode) {
                        taskManager.editingTask = nil
                    }
                } label: {
                    Image(systemName: "calendar")
                        .font(.title3)
                        .foregroundStyle(.primary)
                }
                
                //This is legit just adding a new task. (30 minute task, I may just set startDate and endDate to nil actually.
                Button {
                    let newTask = Task(title: "New Task", startDate: nil, endDate: nil)
                    taskManager.tasks.append(newTask)
                    sheetTask = newTask
                } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.title3)
                        .foregroundStyle(.primary)
                }
            }
        }
        .sheet(item: $sheetTask) { taskToEdit in
            TaskDetailSheet(task: taskToEdit, taskManager: taskManager)
        }
    }
    
    
    private var headerBar: some View {
        HStack {
            Text(selectedDate.formatted(.dateTime.month(.wide).year()))
                .font(.title2.bold())
            
            Spacer()
            
            if !TaskManager.calendar.isDateInToday(selectedDate) {
                Button("Today") {
                    withAnimation { selectedDate = .now }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            
            HStack(spacing: 16) {
                Button { shiftDate(by: -1) } label: {
                    Image(systemName: "chevron.left").font(.headline)
                }
                Button { shiftDate(by: 1) } label: {
                    Image(systemName: "chevron.right").font(.headline)
                }
            }
            .padding(.leading, 8)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
    
    
    //Shifting date depending on the viewMode we are in.
    private func shiftDate(by direction: Int) {
        taskManager.editingTask = nil
        switch viewMode {
        case .day:
            selectedDate = TaskManager.calendar.date(byAdding: .day, value: direction, to: selectedDate) ?? selectedDate
        case .week:
            selectedDate = TaskManager.calendar.date(byAdding: .day, value: 7 * direction, to: selectedDate) ?? selectedDate
        case .month:
            selectedDate = TaskManager.calendar.date(byAdding: .month, value: direction, to: selectedDate) ?? selectedDate
        }
    }
}


#Preview {
    CalendarContentView(taskManager: TaskManager())
}
