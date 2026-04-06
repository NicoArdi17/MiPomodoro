import ActivityKit
import WidgetKit
import SwiftUI

@main
struct PomodoroWidgetBundle: WidgetBundle {
    var body: some Widget {
        PomodoroWidgetLiveActivity()
    }
}

struct PomodoroWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroAttributes.self) { context in
            // --- PANTALLA DE BLOQUEO ---
            HStack {
                VStack(alignment: .leading) {
                    Text(context.state.modeName)
                        .font(.headline)
                        .foregroundColor(context.state.isWork ? .orange : .blue)
                    Text(context.attributes.sessionName)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                
                // LA MAGIA DE LA PAUSA:
                if context.state.isPaused {
                    // Si está pausado, dibujamos un texto congelado
                    Text(context.state.pausedTime)
                        .font(.system(size: 34, weight: .bold, design: .monospaced))
                        .foregroundColor(.gray)
                } else {
                    // Si corre, dejamos que iOS haga la cuenta atrás
                    Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                        .font(.system(size: 34, weight: .bold, design: .monospaced))
                        .foregroundColor(context.state.isWork ? .orange : .blue)
                }
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.8))
            .activitySystemActionForegroundColor(Color.white)
            
        } dynamicIsland: { context in
            // --- ISLA DINÁMICA ---
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Text(context.state.modeName) }
                DynamicIslandExpandedRegion(.trailing) {
                    if context.state.isPaused {
                        Text(context.state.pausedTime)
                    } else {
                        Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) { Text("Concéntrate") }
            } compactLeading: {
                Image(systemName: "timer")
            } compactTrailing: {
                if context.state.isPaused {
                    Text(context.state.pausedTime).frame(maxWidth: 30)
                } else {
                    Text(timerInterval: Date()...context.state.endTime, countsDown: true).frame(maxWidth: 30)
                }
            } minimal: {
                Image(systemName: "timer")
            }
        }
    }
}
