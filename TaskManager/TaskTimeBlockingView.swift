//
//  TaskTimeBlockingView.swift
//  TaskManager
//

import SwiftUI

//Gives a visual for the start time and end time.
struct TaskTimeBlockingView : View {
    var task : Task
    
    var body : some View {
        HStack {
            let timeFormat = Date.FormatStyle.dateTime
                .hour(.twoDigits(amPM: .abbreviated))
                .minute(.twoDigits)
                .month(.abbreviated)
                .day()
            
            if let startDate = task.startDate, let endDate = task.endDate {
                Text("Start Time: \(startDate.formatted(timeFormat))")
                Text("End Time: \(endDate.formatted(timeFormat))")
            } else {
                Text("Start Time: Not Set!")
                Text("End Time: Not Set!")
            }
            
        }

    }
}


#Preview {
    TaskTimeBlockingView(task: Task())
}
