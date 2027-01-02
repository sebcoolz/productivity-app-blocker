//
//  DayRangeSlider.swift
//Overview Idea: Slider deals with a specific 24 hour day, so converts the time to minutes [0...1440], then uses the coordinate system of sliders moving across the screen to convert to minutes, updating the start and end time for timeblock.
//

import SwiftUI

struct DayRangeSlider: View {
    @Binding var startMinutes: Double  //Starting time in minutes for the time-block
    @Binding var endMinutes: Double  //Ending time in minutes for the time-block
    var busyRanges : [ClosedRange<Double>]  // Time-Blocked ranges for the current day already

    private let minMinutes: Double = 0      // 12:00 AM
    private let maxMinutes: Double = 1440   // 12:00 AM next day
    private let step: Double = TaskManager.step      // 5 minute increments
    private let thumbSize: CGFloat = 24
    
    //Sets the minimum allowed starting peg, affected by the other ranges in current day.
    private var allowedMinStart: Double {
        let blockingEnd = busyRanges
            .filter { $0.upperBound <= startMinutes }
            .map(\.upperBound)
            .max() ?? minMinutes
        return max(minMinutes, blockingEnd)
    }
    
    
    //Sets the maximum allowed starting peg, affected by the other ranges in current day.
    private var allowedMaxEnd: Double {
        let blockingStart = busyRanges
            .filter { $0.lowerBound >= endMinutes }
            .map(\.lowerBound)
            .min() ?? maxMinutes
        return min(maxMinutes, blockingStart)
    }
    

    //Based on allowedMinStart and allowedMaxEnd as bounds, lets you move 2 handles in a slider fashion
    var body: some View {
        GeometryReader { geometry in
            let trackWidth = max(geometry.size.width, 1)
            
            let startX = xPosition(for: startMinutes, trackWidth: trackWidth)
            let endX = xPosition(for: endMinutes, trackWidth: trackWidth)

            ZStack(alignment: .leading) {
                
                DayRangeSliderStructure(busyRanges)
                
                
                // Current timeblock segment between start and end
                Capsule()
                    .fill(Color.accentColor)
                    .frame(width: max(endX - startX, 0), height: 6)
                    .offset(x: startX)

                // Start handle
                CircleHandle(thumbSize: thumbSize, handlePos: startX)
                    .gesture(
                        //So apparentaly with coordinate spaces, they  make whatever they are attachking to attach to that coordinate space for their local x positons and stuff. This is important for situations like this where by default, DragGesture attaches to the circlehandle instead of the geometryreader for its coordiantes. Only reason it's of course not completely messing up everything is because we actually have an offest that makes the circle visual of course look shifted. Still though, the draggesture sees it as starting form beginning still.
                        DragGesture(coordinateSpace: .named("SliderTrack"))
                            .onChanged { value in
                                let raw = minutes(for: value.location.x - thumbSize / 2, trackWidth: trackWidth)
                                startMinutes = min(max(raw, allowedMinStart), endMinutes - step)
                            }
                    )

                // End handle
                CircleHandle(thumbSize: thumbSize, handlePos: endX)
                    .gesture(
                        DragGesture()//coordinateSpace: .named("SliderTrack"))
                            .onChanged { value in
                                let raw = minutes(for: value.location.x - thumbSize / 2, trackWidth: trackWidth)
                                endMinutes = max(min(raw, allowedMaxEnd), startMinutes + step)
                            }
                    )
            }
            .coordinateSpace(name: "SliderTrack")
            .frame(height: thumbSize)
        }
        .frame(height: thumbSize)
    }

    // Converts minutes (0...1440) into horizontal X coordinates
    private func xPosition(for minutes: Double, trackWidth: CGFloat) -> CGFloat {
        let ratio = (minutes - minMinutes) / (maxMinutes - minMinutes)
        return CGFloat(ratio) * trackWidth
    }

    // Converts horizontal X coordinates back into 5 minute snapped values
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


struct CircleHandle : View {
    let thumbSize : CGFloat
    let handlePos : CGFloat
    
    var body : some View {
        Circle()
            .fill(Color.white)
            .shadow(radius: 2)
            .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
            .frame(width: thumbSize, height: thumbSize)
            .offset(x: handlePos - thumbSize / 2)
    }
}


#Preview {
    TaskManagerView()
}






