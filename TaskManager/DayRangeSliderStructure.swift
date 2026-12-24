//
//  DayRangeSliderStructure.swift
//

import SwiftUI

// Includes background track and all taken timeslots for the day for the DayRangeSlider
struct DayRangeSliderStructure : View {
    let busyRanges : [ClosedRange<Double>] // Time-Blocked ranges for the current day already
    
    //This is the hidden key we will use to edit the startMinutes and endMinutes from the instance closure when we call it in the TaskTimeblockEditor
    var onSelectSlot: ((Double, Double) -> Void)? // <-- Defined here as a property
    private let step: Double = 5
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
                
                // 2. Visual ranges for existing taken time slots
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

/*
#Preview {
    DayRangeSliderStructure()
}
*/
