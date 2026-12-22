//
//  TaskManager.swift
//

import Foundation


@Observable class TaskManager {
    
    var calendar : Calendar {
        get {
            .current
        }
    }
    var tasks : [Task] = []
    
    func addTask(_ task : Task) {
        tasks.append(task)
    }
    
   
   /*
    Formatting the time for a clean look
    func formattedTime(anchorDate: Date, minutes: Double) -> String {
        minutesToDate(anchorDate : anchorDate, minutes: minutes).formatted(date: .omitted, time: .shortened)
    }*/
    
    //Gives a list of scheduled tasks for the given day
    func scheduledTasks(on day: Date, excluding currentTask: Task? = nil) -> [Task] {
        tasks.filter { other in
            if let currentTask, other.id == currentTask.id { return false }
            guard let start = other.startDate, other.endDate != nil else { return false }
            return calendar.isDate(start, inSameDayAs: day)
        }
    }
    
    //Gives a list of ranges (start time to end time for said task) for the scheduled tasks for the given day
    func busyRanges(on day: Date, excluding currentTask: Task? = nil) -> [ClosedRange<Double>] {
        let startOfDay = calendar.startOfDay(for: day)
        
        return scheduledTasks(on: day, excluding: currentTask)
            .compactMap { other -> ClosedRange<Double>? in
                guard let start = other.startDate, let end = other.endDate else { return nil }
                
                let rawStart = Double(calendar.dateComponents([.minute], from: startOfDay, to: start).minute ?? 0)
                let rawEnd = Double(calendar.dateComponents([.minute], from: startOfDay, to: end).minute ?? 0)
                
                // Clamp to today's 0...1440 slider bounds
                let clampedStart = max(0, rawStart)
                let clampedEnd = min(1440, rawEnd)
                
                guard clampedEnd > clampedStart else { return nil }
                return clampedStart...clampedEnd
                
            }
            .sorted { $0.lowerBound < $1.lowerBound }
    }
    
    //Set initial default times for a given task
    func giveInitialTimes(for task: Task) {
        task.startDate = task.minutesToDate(anchorDate: Date(), minutes: 540)
        task.endDate = task.minutesToDate(anchorDate: Date(), minutes: 600)
    }

}
