//
//  MonthGridView.swift
//  TaskManager
//

import SwiftUI


struct MonthTimelineView: View {
    var taskManager: TaskManager
    let selectedDate: Date
    let onSelectDay: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    private let weekdaySymbols = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    var body: some View {
        let gridDays = taskManager.daysInMonthGrid(containing: selectedDate)

        VStack(spacing: 0) {
            // Weekday Header Row
            HStack(spacing: 0) {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 8)
            Divider()
            // 7-Column Month Grid
            GeometryReader { geometry in
                let rowCount = max(CGFloat(gridDays.count / 7), 5)
                let cellHeight = geometry.size.height / rowCount

                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(gridDays, id: \.self) { day in
                        monthCell(for: day, height: cellHeight)
                    }
                }
            }
        }
    }
    
    private func monthCell(for day: Date, height: CGFloat) -> some View {
        let isToday = TaskManager.calendar.isDateInToday(day)
        let isCurrentMonth = TaskManager.calendar.isDate(day, equalTo: selectedDate, toGranularity: .month)
        let dayTasks = taskManager.scheduledTasks(on: day)

        return VStack(spacing: 4) {
            // Day Number
            Text(day.formatted(.dateTime.day()))
                .font(.caption.weight(isToday ? .bold : .regular))
                .foregroundStyle(isToday ? .white : (isCurrentMonth ? .primary : .secondary.opacity(0.5)))
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 6).fill(isToday ? Color.red : Color.clear))
                .padding(.top, 4)

            // Up to 2 Truncated Task Previews
            VStack(alignment: .leading, spacing: 3) {
                ForEach(dayTasks.prefix(2)) { task in
                    HStack(spacing: 3) {
                        Capsule()
                            .fill(Color.accentColor.opacity(0.6))
                            .frame(width: 2.5, height: 11)

                        Text(task.title)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                }
                
                if dayTasks.count > 2 {
                    Text("\(dayTasks.count - 2) more")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 3)

            Spacer(minLength: 0)
        }
        .frame(height: height)
        .overlay(
            Rectangle()
                .stroke(Color.secondary.opacity(0.15), lineWidth: 0.5)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onSelectDay(day)
        }
    }
}


#Preview {
    
    @Previewable @State var selectedDate : Date = .now
        
    MonthTimelineView(taskManager: TaskManager(), selectedDate: selectedDate, onSelectDay: { tappedDay in
        selectedDate = tappedDay
    })
}
