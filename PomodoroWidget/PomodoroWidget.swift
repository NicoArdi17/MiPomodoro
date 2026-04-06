import ActivityKit
import WidgetKit
import SwiftUI

// 1. El Punto de Entrada (Bundle)
@main
struct PomodoroWidgetBundle: WidgetBundle {
    var body: some Widget {
        PomodoroWidgetLiveActivity()
    }
}

// 2. El Diseño de la Live Activity
struct PomodoroWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PomodoroAttributes.self) { context in
            // =========================================
            // --- A. DISEÑO PANTALLA DE BLOQUEO ---
            // =========================================
            
            // Usamos un ZStack para controlar el espacio absoluto
            ZStack {
                // LADO IZQUIERDO: Información del Modo
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(context.state.modeName)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(context.state.isWork ? .orange : .blue)
                        
                        Text(context.attributes.sessionName)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Spacer() // Empuja esto a la izquierda
                }
                
                // LADO DERECHO: El Tiempo (Alineación forzada)
                HStack {
                    Spacer() // Empuja esto a la derecha
                    if context.state.isPaused {
                        Text(context.state.pausedTime)
                            .font(.system(size: 40, weight: .bold, design: .monospaced))
                            .foregroundColor(.gray)
                    } else {
                        Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                            .font(.system(size: 40, weight: .bold, design: .monospaced))
                            .foregroundColor(context.state.isWork ? .orange : .blue)
                            .multilineTextAlignment(.trailing) // Asegura que el texto en sí se alinee a la derecha
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 15)
            .activityBackgroundTint(Color.black.opacity(0.85))
            .activitySystemActionForegroundColor(Color.white)
            
        } dynamicIsland: { context in
            // =========================================
            // --- B. DISEÑO ISLA DINÁMICA ---
            // =========================================
            DynamicIsland {
                // --- Vista Expandida (Clic largo) ---
                
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Image(systemName: context.state.isWork ? "brain.head.profile" : "cup.and.saucer.fill")
                            .foregroundColor(context.state.isWork ? .orange : .blue)
                        Text(context.state.modeName)
                            .font(.headline)
                    }
                    .padding(.leading, 8)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Image(systemName: "timer")
                        .foregroundColor(.gray)
                        .padding(.trailing, 8)
                }
                
                // Región Inferior: El Tiempo GRANDE y Centrado
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Spacer()
                        if context.state.isPaused {
                            Text(context.state.pausedTime)
                                .font(.system(size: 44, weight: .bold, design: .monospaced))
                                .foregroundColor(.gray)
                        } else {
                            Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                                .font(.system(size: 44, weight: .bold, design: .monospaced))
                                .foregroundColor(context.state.isWork ? .orange : .blue)
                        }
                        Spacer()
                    }
                    .padding(.top, 10)
                }
                
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundColor(context.state.isWork ? .orange : .blue)
            } compactTrailing: {
                // Usamos el mismo enfoque aquí para garantizar la alineación
                HStack {
                    Spacer()
                    if context.state.isPaused {
                        Text(context.state.pausedTime)
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(.gray)
                    } else {
                        Text(timerInterval: Date()...context.state.endTime, countsDown: true)
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(context.state.isWork ? .orange : .blue)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50, alignment: .trailing) // Forzamos ancho fijo para que no baile
                    }
                }
            } minimal: {
                Image(systemName: "timer")
                    .foregroundColor(context.state.isWork ? .orange : .blue)
            }
        }
    }
}
