//
// DayTimeBlockView.swift

//Overview Idea: Using scroll view and using each point to represent 1 minute on screen so [0, 1440] is range of pts representing a full 24 hour day in minutes. Using this for time-blocking.
//Conversion: 1pt to 1 minute. So, (24 hours = 1,440 pt total scroll height)

import SwiftUI

struct DayTimeBlockView: View {
    @Bindable var taskManager: TaskManager
    @State private var selectedDate: Date = .now
    
    //Measures the task for which the sheet will be shown for.
    @State private var sheetTask: Task? = nil
    
    struct constants {
        static let hourHeight: CGFloat = 60
        //static let step: Double = 5
        static let handleHitSize: CGFloat = 24
    }
        
    var body: some View {
        VStack(spacing: 0) {
            // 1. Top Navigation Header (Month/Day + Left/Right Arrows)
            headerBar(selectedDate: $selectedDate)
            
            Divider()
            
            // 2. Scrollable 24-Hour Canvas
            ScrollViewReader { proxy in
                ScrollView(.vertical) {
                    
                    HStack(alignment: .top, spacing: 0) {
                        // Left Gutter: Timezone + Hour Labels
                        hourLabelsColumn()
                        
                        // Right Canvas: Grid Lines + Task Rectangles + Current Time Line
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
                                    /*Text("Task ID is \(task.id)")
                                     if let taskManager.editingTask {
                                     Text("Editing task ID is \(editingTask)")
                                     } else {
                                     Text("Editing Task is nil")
                                     }*/
                                    
                                    if taskManager.editingTask?.id == task.id {
                                        editableTaskBlock(minuteBounds: minuteBounds(for: task), busy: taskManager.busyRanges(on: selectedDate, excluding: task), task: task, sheetTask: $sheetTask, selectedDate: selectedDate)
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
                        .coordinateSpace(name: "VerticalTimeline")
                        .frame(height: DayTimeBlockView.constants.hourHeight * 25)
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 12)
                }
                .onAppear {
                    // Auto-scroll to 8:00 AM (or current hour) when opened
                    let targetHour = taskManager.isToday(selectedDate)
                    ? max(Calendar.current.component(.hour, from: .now) - 2, 0)
                    : 8
                    proxy.scrollTo("hour-\(targetHour)", anchor: .top)
                }
            }
        }.sheet(item: $sheetTask) { taskToEdit in
            TaskDetailSheet(task: taskToEdit, taskManager: taskManager)
        }
    }
    
    
    // MARK: - Tap Empty Space -> Create 5-Minute Task
    private func createNewTask(atY y: CGFloat) {
        let totalHeight = DayTimeBlockView.constants.hourHeight * 24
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


#Preview {
    DayTimeBlockView(taskManager: TaskManager())
}
