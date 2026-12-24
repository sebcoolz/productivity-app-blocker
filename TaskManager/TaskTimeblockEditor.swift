//
//  TimeBlockTaskEditor.swift
//

import SwiftUI

//Handles the timeblock editor for one task over its single day.
struct TaskTimeblockEditor: View {
    var task: Task
    @Environment(\.calendar) private var calendar
    @State private var startMinutes: Double = 540 // 9:00 AM
    @State private var endMinutes: Double = 600 // 10:00 AM
    var busyRanges : [ClosedRange<Double>]
    
    private var anchorDay: Date {
        task.startDate ?? Date()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(formattedTime(minutes: startMinutes))
                Text("–")
                Text(formattedTime(minutes: endMinutes))
                Spacer()
                Text("\(Int(endMinutes - startMinutes)) min")
                    .foregroundStyle(.secondary)
            }
            .font(.headline)
            
            if (task.startDate != nil && task.endDate != nil) {
                DayRangeSlider(startMinutes: $startMinutes, endMinutes: $endMinutes, busyRanges: busyRanges)
                .onChange(of: startMinutes) { _, newStart in
                    task.startDate = minutesToDate(for: newStart)
                }
                .onChange(of: endMinutes) { _, newEnd in
                    task.endDate = minutesToDate(for: newEnd)
                }
            } else {
                DayRangeSliderStructure(busyRanges) {
                    tappedStart, tappedEnd in
                    task.startDate = minutesToDate(for: tappedStart)
                    startMinutes = tappedStart
                    task.endDate = minutesToDate(for: tappedEnd)
                    endMinutes = tappedEnd
                }
            }
        }
        .padding()
    }

    //converts the minutes to the date for the current day (ex: 540 -> 9:00AM)
    private func minutesToDate(for minutes: Double) -> Date {
        return task.minutesToDate(anchorDate: anchorDay, minutes: minutes)
    }

    //Formats to show time in a clean manner
    private func formattedTime(minutes: Double) -> String {
        minutesToDate(for: minutes).formatted(date: .omitted, time: .shortened)
    }
}


#Preview {
    TaskManagerView()
}
