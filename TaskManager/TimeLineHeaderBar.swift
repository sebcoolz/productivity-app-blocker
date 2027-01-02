//
//  TimeLineHeaderBar.swift
//  TaskManager
//

import SwiftUI

struct TimeLineHeaderBar : View {
    @Binding var selectedDate: Date
    let weekDays : [Date]
    var allowDaySelection: Bool
    private let timeColumnWidth: CGFloat = 46
    private let tameBlue = Color.blue.opacity(0.72)
    
    var body : some View {
        HStack(spacing: 0) {
            Text(TimeZone.current.abbreviation() ?? "")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(width: timeColumnWidth)
            
            ForEach(weekDays, id: \.self) { day in
                let isToday = TaskManager.calendar.isDateInToday(day)
                let isSelected = allowDaySelection && TaskManager.calendar.isDate(day, inSameDayAs: selectedDate)
                
                VStack(spacing: 4) {
                    Text(day.formatted(.dateTime.weekday(.short)).prefix(2))
                        .font(.caption2)
                        .foregroundStyle(isToday ? .red : (isSelected ? tameBlue : .secondary))
                    
                    Text(day.formatted(.dateTime.day()))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(dayTextColor(isToday: isToday, isSelected: isSelected))
                        .frame(width: 28, height: 26)
                        .background(dayBackground(isToday: isToday, isSelected: isSelected))
                    
                    
                    /*
                     (may get rid of this design)
                     Text(day.formatted(.dateTime.day()))
                     .font(.caption.weight(.semibold))
                     .foregroundStyle(isToday ? .white : .primary)
                     .padding(.horizontal, 7)
                     .padding(.vertical, 3)
                     .background(RoundedRectangle(cornerRadius: 6).fill(isToday ? Color.red : Color.clear))
                     */
                    
                }
                .frame(maxWidth: .infinity)
                .containerShape(Rectangle())
                .onTapGesture {
                    guard allowDaySelection else { return }
                    withAnimation(.snappy(duration: 0.2)) {
                        selectedDate = day
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 6)
        
        Divider()
        
    }
        
    private func dayTextColor(isToday: Bool, isSelected: Bool) -> Color {
        if isSelected { return .white }
        if isToday { return .red }
        return .primary
    }
        
    @ViewBuilder
    private func dayBackground(isToday: Bool, isSelected: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 7, style: .continuous)
        if isSelected && isToday {
            shape.fill(Color.red)
        } else if isSelected {
            shape.fill(tameBlue)
        } else if isToday {
            shape.stroke(Color.red, lineWidth: 1.5)
        }
    }
}

/*
#Preview {
    @Previewable @State var selectedDate : Date
    
    TimeLineHeaderBar(selectedDate: $selectedDate,)
    let weekDays : [Date]
    var allowDaySelection: Bool
}*/
