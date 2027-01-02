//
//  TaskManagerApp.swift
//

import SwiftUI

@main
struct TaskManagerApp: App {
    var body: some Scene {
        WindowGroup {
            CalendarContentView(taskManager: TaskManager())
        }
    }
}
