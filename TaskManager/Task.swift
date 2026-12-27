//
//  Task.swift
//

import Foundation

@Observable class Task : Identifiable {
    let id : UUID = UUID()
    var title : String
    var description : String?
    var isCompleted : Bool
    var haveTime : Bool {
        didSet {
            if !haveTime {
                startDate = nil
                endDate = nil
            }
        }
    }
    
    var startDate : Date?
    var endDate : Date?
    
    /*
     Not needed anymore due to the TaskManager.calendar being static now
    var calendar : Calendar {
        get {
            .current
        }
    }*/
    
    init(
        title: String = "Untitled",
        description: String? = nil,
        isCompleted: Bool = false,
        haveTime : Bool = false,
        startDate: Date? = nil,
        endDate: Date? = nil
    ) {
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.haveTime = haveTime
        self.startDate = startDate
        self.endDate = endDate
    }
    
    //Converts minutes to a specific date (Given an anchor date for which the specific day will be for the minutes)
    func minutesToDate(anchorDate: Date, minutes : Double) -> Date {
        let startOfDay = TaskManager.calendar.startOfDay(for: anchorDate)
        return TaskManager.calendar.date(byAdding: .minute, value: Int(minutes), to: startOfDay) ?? startOfDay
    }
    
    //Converts a date to minutes (0...1440), only measures minutes in a single day
    func dateToMinutes(time : Date) -> Double {
        //guard let time else {return 0}
       // let startOfDay = TaskManager.calendar.startOfDay(for: time)
        let difference = TaskManager.calendar.dateComponents([.minute], from: TaskManager.startOfDay(for: time), to: time)
        return Double(((difference.minute ?? 0) / 5) * 5)
    }
    
    //Increase the current timeblock by a given number of days.
    func shiftByDays(_ days: Int) {
        //Actually smart strat lowkey. Just doing if let for the optional
        if let startDate {
            self.startDate = TaskManager.calendar.date(byAdding: .day, value: days, to: startDate)
        }
        if let endDate {
            self.endDate = TaskManager.calendar.date(byAdding: .day, value: days, to: endDate)
        }
    }
    
}

