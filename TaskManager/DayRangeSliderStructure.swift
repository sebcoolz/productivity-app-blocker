//
//  DayRangeSliderStructure.swift
//

import SwiftUI

// Includes background track and all taken timeslots for the day for the DayRangeSlider
struct DayRangeSliderStructure : View {
    let busyRanges : [ClosedRange<Double>] // Time-Blocked ranges for the current day already
    
    //This is the hidden key we will use to edit the startMinutes and endMinutes from the instance closure when we call it in the TaskTimeblockEditor
    var onSelectSlot: ((Double, Double) -> Void)? // <-- Defined here as a property
    private let step: Double = TaskManager.step
    private let minMinutes: Double = 0
    private let maxMinutes: Double = 1440
    private let thumbSize: CGFloat = 24
        
    init (_ busyRanges : [ClosedRange<Double>], onSelectSlot : ((Double, Double) -> Void)? = nil) {
        self.busyRanges = busyRanges
        self.onSelectSlot = onSelectSlot
    }
    
    var body : some View {
        GeometryReader { geometry in
            let trackWidth = geometry.size.width
            
            //Basically what was happening was it started from the center of the ZStack since that's the default it starts at.
            ZStack(alignment: .leading) {
                // 1. Full day background track
                Capsule()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 6)
                
                
                // 2. 1-Hour tick marks (0 through 24)
                    ForEach(0...24, id: \.self) { hour in
                        let hourX = xPosition(for: Double(hour * 60), trackWidth: trackWidth)
                        let isMajorHour = (hour % 6 == 0) // 12 AM, 6 AM, 12 PM, 6 PM, 12 AM

                        VStack(spacing: 2) {
                            Rectangle()
                                .fill(Color.secondary.opacity(isMajorHour ? 0.65 : 0.3))
                                .frame(width: isMajorHour ? 1.5 : 1, height: isMajorHour ? 12 : 8)

                            if isMajorHour {
                                Text(shortHourLabel(hour))
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundStyle(.secondary)
                                    .fixedSize()
                            }
                        }
                        .offset(x: hourX - 0.5, y: isMajorHour ? 6 : 0)
                        //0.5
                        //thumbSize / 2
                    }
                
                // 3. Visual ranges for existing taken time slots
                ForEach(busyRanges, id: \.self) { range in
                    let busyStartX = xPosition(for: range.lowerBound, trackWidth: trackWidth)
                    let busyEndX = xPosition(for: range.upperBound, trackWidth: trackWidth)
                    Capsule()
                        .fill(Color.red.opacity(0.35))
                        .frame(width: max(busyEndX - busyStartX, 2), height: 6)
                        .offset(x: busyStartX)
                }
            }
            .frame(height: thumbSize)
            .contentShape(Rectangle()) // Makes the entire 24pt height tappable, not just the 6pt line!
            .onTapGesture { location in
                guard let onSelectSlot else { return }
                handleTrackTap(at: location.x, trackWidth: trackWidth, onSelectSlot: onSelectSlot)
            }
            
        }
    }
    
    private func shortHourLabel(_ hour: Int) -> String {
        switch hour {
        case 0, 24: return "12a"
        case 6: return "6a"
        case 12: return "12p"
        case 18: return "6p"
        default: return "\(hour % 12)"
        }
    }
    
    
    private func handleTrackTap(at x: CGFloat, trackWidth: CGFloat, onSelectSlot: ((Double, Double) -> Void)) {
        let tappedStart = min(minutes(for: x, trackWidth: trackWidth, shouldRound: false), maxMinutes - step)
        let tappedEnd = tappedStart + step

        let overlaps = busyRanges.contains { busy in
            tappedStart < busy.upperBound && tappedEnd > busy.lowerBound
        }

        guard !overlaps else { return }
        onSelectSlot(tappedStart, tappedEnd)
    }
    
    
    //In a clean check or something, try to find a way to make it so you don't need theese 2 duplicate functions as in DayRangeSlider
    private func xPosition(for minutes: Double, trackWidth: CGFloat) -> CGFloat {
        let ratio = (minutes - minMinutes) / (maxMinutes - minMinutes)
        return CGFloat(ratio) * trackWidth
    }
    
    private func minutes(for x: CGFloat, trackWidth: CGFloat, shouldRound: Bool = true) -> Double {
        let clampedX = min(max(x, 0), trackWidth)
        let ratio = Double(clampedX / trackWidth)
        let rawMinutes = minMinutes + ratio * (maxMinutes - minMinutes)
        
        if shouldRound {
            return (rawMinutes / step).rounded() * step
        } else {
            // Floors down to the start of the 5-minute slot (e.g., 598 -> 595)
            return Double((Int(rawMinutes) / Int(step)) * Int(step))
        }
    }


}

#Preview {
    TaskManagerView()
}

/*
#Preview {
    DayRangeSliderStructure()
}
*/
