//
//  TaskOverviewView.swift
//  TaskManager
//
//  Created by Sebastian  Herrera on 12/20/26.
//

import SwiftUI

//Gives a toolbar overview for a specific task (Includes title, completion checkbox, and time icon to enable the time for a task).
struct TaskOverviewView : View {
    var task : Task
    let taskManager : TaskManager
    
    var body : some View {
        HStack {
            Text("Task: \(task.title)")
            
            Spacer()
            
            Image(systemName: task.isCompleted ? "checkmark.square.fill" : "square")
                .font(.title2)
                .foregroundStyle(task.isCompleted ? .blue : .secondary)
                .onTapGesture {_ in
                    task.isCompleted.toggle()
                }
            
            Image(systemName: "clock")
                .font(.title2)
                .foregroundStyle(task.haveTime ? .blue : .secondary)
                .onTapGesture {_ in
                    task.haveTime.toggle()
                    taskManager.giveInitialTimes(for: task)
                }
        }
    }
}


#Preview {
    TaskOverviewView(task: Task(), taskManager: TaskManager())
}
