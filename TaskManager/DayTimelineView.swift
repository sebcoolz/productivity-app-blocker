//
// DayTimeBlockView.swift

//Overview Idea: Using scroll view and using each point to represent 1 minute on screen so [0, 1440] is range of pts representing a full 24 hour day in minutes. Using this for time-blocking.
//Conversion: 1pt to 1 minute. So, (24 hours = 1,440 pt total scroll height)

import SwiftUI

struct DayTimelineView : View {
    @Bindable var taskManager: TaskManager
    
    //perhaps change this to let since I genuinely don't think we have to change this in this or any child view of course.
    let selectedDate: Date
    @Binding var sheetTask: Task? //Measures the task for which the sheet will be shown for.
    let isCompact : Bool
        
    var body: some View {
        VStack(spacing: 0) {
            // 1. Top Navigation Header (Month/Day + Left/Right Arrows)
            //headerBar(selectedDate: $selectedDate)
            
            Divider()
            
            // 2. Scrollable 24-Hour Canvas
            ScrollViewReader { proxy in
                ScrollView(.vertical) {
                    
                    HStack(alignment: .top, spacing: 0) {
                        // Left Gutter: Timezone + Hour Labels
                        hourLabelsColumn()
                        
                        // Right Canvas: Grid Lines + Task Rectangles + Current Time Line
                        TimeBlockView(taskManager: taskManager, selectedDate: selectedDate, sheetTask: $sheetTask, isCompact: isCompact)
                    }
                    .padding(.vertical, 12)
                }
                .onAppear {
                    // Auto-scroll to 8:00 AM (or current hour) when opened
                    let targetHour = taskManager.isToday(selectedDate)
                    ? max(Calendar.current.component(.hour, from: .now) - 2, 0)
                    : 8
                    proxy.scrollTo("hour-\(targetHour)", anchor: .top)
                }
            }
        }
    }

    
}


#Preview {
    //@Previewable @State var selectedDate : Date = Date.now
    @Previewable @State var sheetTask : Task? = nil
    
    DayTimelineView(taskManager: TaskManager(), selectedDate : .now, sheetTask : $sheetTask, isCompact : false)
}
