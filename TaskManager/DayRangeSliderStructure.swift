//
//  DayRangeSliderStructure.swift
//

import SwiftUI

// Includes background track and all taken timeslots for the day for the DayRangeSlider
struct DayRangeSliderStructure : View {
    let busyRanges : [ClosedRange<Double>] // Time-Blocked ranges for the current day already

    let trackWidth : CGFloat
    let xPosition : (Double, CGFloat) -> CGFloat //Double (Represents minutes to get the xPosition for), CGFloat (Represents track width)
    
    init (_ busyRanges : [ClosedRange<Double>], _ trackWidth : CGFloat, _ xPosition : @escaping (Double, CGFloat) -> CGFloat) {
        self.busyRanges = busyRanges
        self.trackWidth = trackWidth
        self.xPosition = xPosition
    }
    
    var body : some View {
        // 1. Full day background track
        Capsule()
            .fill(Color.secondary.opacity(0.2))
            .frame(height: 6)
        
        // 2. Visual ranges for existing taken time slots
        ForEach(busyRanges, id: \.self) { range in
            let busyStartX = xPosition(range.lowerBound, trackWidth)
            let busyEndX = xPosition(range.upperBound, trackWidth)
            Capsule()
                .fill(Color.red.opacity(0.35))
                .frame(width: max(busyEndX - busyStartX, 2), height: 6)
                .offset(x: busyStartX)
        }
    }
}

/*
#Preview {
    DayRangeSliderStructure()
}
*/
