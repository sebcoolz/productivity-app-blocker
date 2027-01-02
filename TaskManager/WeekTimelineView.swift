//
//  WeeklyTimeBlockView.swift
//  TaskManager
//

import SwiftUI


struct WeekTimelineView: View {
    var taskManager: TaskManager
    let selectedDate: Date
    @Binding var sheetTask: Task?
    let isCompact: Bool
    
    private let timeColumnWidth: CGFloat = 46
    
    var body: some View {
        let weekDays = taskManager.daysInWeek(containing: selectedDate)
        
        VStack(spacing: 0) {
            // Top 7-Day Strip (Su 27 ... Sa 2)
            
            // Scrollable 7-Column 24-Hour Grid
            ScrollView(.vertical) {
                HStack(alignment: .top, spacing: 0) {
                    // Hour Labels Column
                    VStack(spacing: 0) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text(hour == 0 ? "" : formatHour(hour))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .padding(.trailing, 6)
                                .offset(y: -7)
                                .frame(width: timeColumnWidth, height: CalendarContentView.constants.hourHeight, alignment: .topTrailing)
                        }
                    }
                    
                    // 7 Side-by-Side Day Columns
                    HStack(spacing: 0) {
                        ForEach(weekDays, id: \.self) { day in
                            TimeBlockView(taskManager: taskManager, selectedDate: day, sheetTask: $sheetTask, isCompact: isCompact)
                        }
                    }
                }
            }
        }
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
    
    // MARK: - Tap Empty Space -> Create 5-Minute Task
    private func createNewTask(atY y: CGFloat, for day: Date) {
        let totalHeight = CalendarContentView.constants.hourHeight * 24
        let clampedY = min(max(y, 0), totalHeight)
        let rawMinutes = Double(clampedY / totalHeight) * 1440
        let tappedStart = min(Double((Int(rawMinutes) / Int(TaskManager.step)) * Int(TaskManager.step)), (1440 - TaskManager.step)) //1435)
        let tappedEnd = tappedStart + TaskManager.step
        
        let busy = taskManager.busyRanges(on: day)
        let overlaps = busy.contains { range in
            tappedStart < range.upperBound && tappedEnd > range.lowerBound
        }
        guard !overlaps else { return }
        
        let startOfDay = TaskManager.calendar.startOfDay(for: day)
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
    
    private func formatHour(_ hour: Int) -> String {
        let date = TaskManager.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        return date.formatted(.dateTime.hour())
    }
    
}




#Preview {
    @Previewable @State var sheetTask : Task? = nil
    
    WeekTimelineView(taskManager: TaskManager(), selectedDate: .now, sheetTask: $sheetTask, isCompact: true)
}
