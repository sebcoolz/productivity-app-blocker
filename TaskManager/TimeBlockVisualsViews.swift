//
//  TimeBlockVisualsViews.swift
//  TaskManager
//

import SwiftUI

//Don't really see a point in this so may delete eventually though.
// MARK: - Red Current Time Line (Notion Style)
struct currentTimeIndicator : View {
    
    let currentMinuteOfDay : Double
    
    var body : some View {
        let nowMinutes = currentMinuteOfDay
        let yOffset = (nowMinutes / 60.0) * CalendarContentView.constants.hourHeight //Offset from top by which to now show red line
        
        return HStack(spacing: 0) {
            Circle()
                .fill(Color.red)
                .frame(maxWidth: 8, maxHeight: 8)
                .offset(x: -4)
            
            Rectangle()
                .fill(Color.red)
                .frame(maxHeight: 1.5)
        }
        .offset(y: yOffset - 4)
    }
}


// MARK: - Horizontal Hour Lines
struct hourGridLines : View {
        
    var body : some View {
        VStack(spacing: 0) {
            ForEach(0..<TimeBlockConstants.hourLimit, id: \.self) { index in
                VStack(spacing: 0) {
                    Divider()
                    //Text("\(index)")
                    Spacer()
                }
                .frame(height: CalendarContentView.constants.hourHeight)
            }
        }
    }
}


// MARK: - Header Bar
struct headerBar : View {
    
    @Binding var selectedDate: Date
    
    var body : some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(selectedDate.formatted(.dateTime.month(.wide).year()))
                    .font(.title2.bold())
                Text(selectedDate.formatted(.dateTime.weekday(.wide).day()))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if !isToday(selectedDate) {
                Button("Today") {
                    withAnimation { selectedDate = .now }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            
            HStack(spacing: 16) {
                Button {
                    selectedDate = shiftSelectedDate(by: -1, current: selectedDate)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                }
                
                Button {
                    selectedDate = shiftSelectedDate(by: 1, current: selectedDate)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.headline)
                }
            }
            .padding(.leading, 8)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }
    
    
    func shiftSelectedDate(by days: Int, current: Date) -> Date {
        TaskManager.calendar.date(byAdding: .day, value: days, to: current) ?? current
    }
    
    // Check if the viewed day is Today (useful for showing the red current-time line)
    func isToday(_ date: Date) -> Bool {
        TaskManager.calendar.isDateInToday(date)
    }
    
}


// MARK: - Left Hour Gutter (1 AM ... 11 PM)
struct hourLabelsColumn : View {
    
    private let selectedDate: Date = .now
    private let timeColumnWidth: CGFloat = 54
    
    var body : some View {
        VStack(spacing: 0) {
            ForEach(0..<TimeBlockConstants.hourLimit, id: \.self) { hour in
                ZStack(alignment: .topTrailing) {
                    if hour == 0 {
                        // Show local timezone abbreviation at top like Notion Calendar
                        Text(TimeZone.current.abbreviation() ?? "")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                            .padding(.trailing, 8)
                    } else {
                        Text(hour < (TimeBlockConstants.hourLimit - 1) ? formatHour(hour) : "12AM")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.trailing, 8)
                            .offset(y: -7) // Centers text right on the horizontal grid line
                    }
                }
                .frame(width: timeColumnWidth, height: CalendarContentView.constants.hourHeight, alignment: .topTrailing)
                .id("hour-\(hour)") // Anchor for ScrollViewReader
            }
        }
    }
    
    
    private func formatHour(_ hour: Int) -> String {
        let date = TaskManager.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        return date.formatted(.dateTime.hour())
    }
}

struct TimeBlockConstants {
    static let hourLimit : Int = 25
}



/*
#Preview {
    TimeBlockVisualsViews()
}
*/
