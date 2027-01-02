//
//  TaskManager.swift
//

import Foundation


@Observable class TaskManager {
    
    static let step : Double = 15
    //static let stepInt : Int = (Int) (stepMins)
        
    //get property is implicit. This is read-only since no set is explicitly mentioned.
    static var calendar : Calendar { .current }
    
    static func startOfDay(for date: Date = .now) -> Date {
        calendar.startOfDay(for: date)
    }
    
    var tasks : [Task] = []
    var editingTask: Task? = nil
    
    func addTask(_ task : Task) {
        tasks.append(task)
    }
    
    //Gives a list of scheduled tasks for the given day
    func scheduledTasks(on day: Date, excluding currentTask: Task? = nil) -> [Task] {
        tasks.filter { other in
            if let currentTask, other.id == currentTask.id { return false }
            guard let start = other.startDate, other.endDate != nil else { return false }
            return TaskManager.calendar.isDate(start, inSameDayAs: day)
        }
    }
    
    //Gives a list of ranges (start time to end time for said task) for the scheduled tasks for the given day
    func busyRanges(on day: Date, excluding currentTask: Task? = nil) -> [ClosedRange<Double>] {
        //let startOfDay = TaskManager.calendar.startOfDay(for: day)
        
        return scheduledTasks(on: day, excluding: currentTask)
            .compactMap { other -> ClosedRange<Double>? in
                guard let start = other.startDate, let end = other.endDate else { return nil }
                
                let rawStart = Double(TaskManager.calendar.dateComponents([.minute], from: TaskManager.startOfDay(for: day), to: start).minute ?? 0)
                let rawEnd = Double(TaskManager.calendar.dateComponents([.minute], from: TaskManager.startOfDay(for: day), to: end).minute ?? 0)
                
                // Clamp to today's 0...1440 slider bounds
                let clampedStart = max(0, rawStart)
                let clampedEnd = min(1440, rawEnd)
                
                guard clampedEnd > clampedStart else { return nil }
                return clampedStart...clampedEnd
                
            }
            .sorted { $0.lowerBound < $1.lowerBound }
    }
    
    //This will be important for the weekly view for the Calendar.
    // Returns the 7 dates (Sunday through Saturday) containing `date`
    func daysInWeek(containing date: Date) -> [Date] {
        guard let weekInterval = TaskManager.calendar.dateInterval(of: .weekOfYear, for: date) else { return [] }
        
        //compactMap is just a clean way to deal with nil even though it should never come down to returning that
        return (0..<7).compactMap { offset in
            TaskManager.calendar.date(byAdding: .day, value: offset, to: weekInterval.start)
        }
    }
    
    
    //Kind of a strange function. This essentially starts the month at the beginning and keeps going overlapping to either stopping at the end of the month or a little extra days in order to keep the rectangle shape.
    // Returns a 35 or 42-day grid padded with leading/trailing days to align columns with Sun-Sat
    func daysInMonthGrid(containing date: Date) -> [Date] {
        guard let monthInterval = TaskManager.calendar.dateInterval(of: .month, for: date),
              let firstWeek = TaskManager.calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else { return [] }
            
        var days: [Date] = []
        var current = firstWeek.start
        // Always fill complete 7-day weeks until we pass the end of the month
        //Note, this < monthInterval.end has the end actually referring to midnight of the last day which technically just means the next day at that point, since we are of course referring to the very beginning like midnight of the start of the month.
        while current < monthInterval.end || days.count % 7 != 0 {
            days.append(current)
            current = TaskManager.calendar.date(byAdding: .day, value: 1, to: current) ?? current
        }
        return days
    }
    
    
    // Check if the viewed day is Today (useful for showing the red current-time line)
    func isToday(_ date: Date) -> Bool {
        TaskManager.calendar.isDateInToday(date)
    }
    
    // Current minute of the day (0...1440) for the red "now" indicator line
    func currentMinuteOfDay() -> Double {
        //let now = Date.now
        //let startOfDay = TaskManager.calendar.startOfDay(for: Date.now)
        let mins = TaskManager.calendar.dateComponents([.minute], from: TaskManager.startOfDay(), to: Date.now).minute ?? 0
        return Double(mins)
    }
    
    //Shifting this day will depend on the view?
    func shiftSelectedDate(by days: Int, current: Date) -> Date {
        TaskManager.calendar.date(byAdding: .day, value: days, to: current) ?? current
    }
    
    func giveInitialTimes(for task: Task) {
        task.startDate = task.minutesToDate(anchorDate: Date(), minutes: 540)
        task.endDate = task.minutesToDate(anchorDate: Date(), minutes: 600)
    }



}
