//
//  ContentView.swift
//  TaskManager
//

import SwiftUI

//The main visual for the task manager, including time blocking features
struct TaskManagerView: View {
    @State var taskManager = TaskManager()
    
    var body: some View {
        List {
            ForEach (taskManager.tasks) {task in
                VStack {
                    TaskOverviewView(task: task, taskManager: taskManager)
                    if task.haveTime {
                        TaskTimeBlockingView(task: task)
                        Text("haveTime is true")
                        if let startDate = task.startDate {
                            TaskTimeblockEditor(task: task, busyRanges :  taskManager.busyRanges(on: startDate, excluding: task))
                        }
                    }
                    
                    HStack {
                        Text("Increment Day")
                        Image(systemName: "plus")
                            .font(.title2)
                            .onTapGesture {_ in
                                task.shiftByDays(1)
                            }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    
                }
            }
        }
        
        Button {
            taskManager.addTask(Task())
        } label: {
            Label("Add Task", systemImage: "plus")
                .font(Font.body.bold())
                .foregroundStyle(Color.primary)
        }
        
    }
}

#Preview {
    TaskManagerView()
}
