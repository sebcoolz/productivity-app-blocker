//
//  TaskBlocks.swift
//  TaskManager
//

import SwiftUI

// MARK: - Non-Selected Task Block (Tap to Select & Edit)
struct staticTaskBlock : View {
    let minuteBounds : (Double, Double)?
    @Binding var editingTask : Task?
    let task : Task
        
    var body : some View {
        if let (startMins, endMins) = minuteBounds {
            let topY = CGFloat(startMins / 60.0) * CalendarContentView.constants.hourHeight
            let height = CGFloat((endMins - startMins) / 60.0) * CalendarContentView.constants.hourHeight
            
            taskCardContent(task: task, durationMins: endMins - startMins, height: height, isEditing: false)
                .offset(y: topY)
                .onTapGesture {
                    editingTask = task
                }
        }
    }
}


// MARK: - Active Selected Task Block (Top & Bottom Resize Handles)
struct editableTaskBlock : View {
    
    let minuteBounds : (Double, Double)?
    let busy : [ClosedRange<Double>]
    let task : Task
    @Binding var sheetTask : Task?
    
    //let step: Double = 5
    let selectedDate : Date
    let spaceName : String
    
    var body : some View {
        if let (startMins, endMins) = minuteBounds {
            let allowedMinStart = max(0, busy.filter { $0.upperBound <= startMins }.map(\.upperBound).max() ?? 0)
            let allowedMaxEnd = min(1440, busy.filter { $0.lowerBound >= endMins }.map(\.lowerBound).min() ?? 1440)
            
            let topY = CGFloat(startMins / 60.0) * CalendarContentView.constants.hourHeight
            let bottomY = CGFloat(endMins / 60.0) * CalendarContentView.constants.hourHeight
            let height = max(bottomY - topY, TaskManager.step)
            
            ZStack(alignment: .topLeading) {
                taskCardContent(task: task, durationMins: endMins - startMins, height: height, isEditing: true)
                    .overlay(alignment: .topTrailing) {
                        if height >= 22 {
                            Button {
                                sheetTask = task
                            } label: {
                                Image(systemName: "info.circle.fill")
                                    .font(.caption)
                                    .foregroundStyle(Color.accentColor)
                                    .padding(6)
                            }
                            .padding(.trailing, 8)
                        }
                    }
                    .onTapGesture {
                        sheetTask = task
                    }
                    .offset(y: topY)
                    
                
                // Top Handle -> Adjusts startDate
                VerticalHandle(posY: topY, alignment: .leading)
                    .highPriorityGesture(
                        DragGesture(coordinateSpace: .named(spaceName))
                            .onChanged { value in
                                let raw = snappedMinutes(forY: value.location.y)
                                let clamped = min(max(raw, allowedMinStart), endMins - TaskManager.step)
                                updateTaskTime(task, startMins: clamped, endMins: endMins)
                            }
                    )
                
                // Bottom Handle -> Adjusts endDate
                VerticalHandle(posY: bottomY, alignment: .trailing)
                    .highPriorityGesture(
                        DragGesture(coordinateSpace: .named(spaceName))
                            .onChanged { value in
                                let raw = snappedMinutes(forY: value.location.y)
                                let clamped = max(min(raw, allowedMaxEnd), startMins + TaskManager.step)
                                updateTaskTime(task, startMins: startMins, endMins: clamped)
                            }
                    )
            }
        }
    }
    
    private func updateTaskTime(_ task: Task, startMins: Double, endMins: Double) {
        task.startDate = TaskManager.calendar.date(byAdding: .minute, value: Int(startMins), to: TaskManager.startOfDay(for: selectedDate))
        task.endDate = TaskManager.calendar.date(byAdding: .minute, value: Int(endMins), to: TaskManager.startOfDay(for: selectedDate))
    }
    
    
    private func snappedMinutes(forY y: CGFloat) -> Double {
        let totalHeight = CalendarContentView.constants.hourHeight * 24
        let clampedY = min(max(y, 0), totalHeight)
        let raw = Double(clampedY / totalHeight) * 1440
        return (raw / TaskManager.step).rounded() * TaskManager.step
    }
    
}


// MARK: - Shared Card Appearance
struct taskCardContent: View {
    
    let task : Task
    let durationMins : Double
    let height : CGFloat
    let isEditing : Bool
    
    var body : some View {
        VStack(alignment: .leading, spacing: 2) {
            if height >= 14 {
                Text(task.title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(nil)
            }
            if height >= 30, let start = task.startDate, let end = task.endDate {
                Text("\(start.formatted(date: .omitted, time: .shortened)) – \(end.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(nil)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, height >= 20 ? 4 : 1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: height, alignment: .top)
        .background(
            RoundedRectangle(cornerRadius: height >= 12 ? 6 : 3)
                .fill(Color.accentColor.opacity(isEditing ? 0.28 : 0.18))
        )
        .overlay(
            RoundedRectangle(cornerRadius: height >= 12 ? 6 : 3)
                .stroke(Color.accentColor, lineWidth: isEditing ? 2 : 1)
        )
        .padding(.horizontal, 6)
    }
}


struct VerticalHandle: View {
    let posY: CGFloat
    let alignment: Alignment // .leading for top handle, .trailing for bottom handle


    var body: some View {
        Circle()
            .fill(Color.white)
            .shadow(radius: 2)
            .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
            .frame(width: 14, height: 14)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, alignment: alignment)
            .frame(height: CalendarContentView.constants.handleHitSize)
            .contentShape(Rectangle())
            .offset(y: posY - CalendarContentView.constants.handleHitSize / 2)
    }
}

/*
#Preview {
    TaskBlocks()
}*/
