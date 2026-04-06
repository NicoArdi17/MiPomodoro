import SwiftUI

struct ContentView: View {
    @StateObject var model = PomodoroModel()
    @State private var showTimeSelector = false
    
    var body: some View {
        NavigationView {
            VStack {
                switch model.mode {
                    
                // =========================================
                // --- A. PANTALLA DE BIENVENIDA (Rediseñada) ---
                // =========================================
                case .welcome:
                    VStack { // VStack principal sin spacing fijo para usar Spacers
                        
                        // 1. Espacio superior suave (respeta Safe Area)
                        Spacer(minLength: 20)
                        
                        // 2. SECCIÓN LOGO: Cambiado a Reloj de Arena
                        // SF Symbol distintivo: hourglass.bottomhalf.filled
                        Image(systemName: "hourglass.bottomhalf.filled")
                            .font(.system(size: 80))
                            .foregroundColor(.orange)
                            .frame(width: 150, height: 150)
                            .background(Circle().fill(.orange.opacity(0.1)))
                        
                        // 3. Espaciado dinámico
                        Spacer()
                        
                        // 4. SECCIÓN TÍTULO
                        VStack(spacing: 8) {
                            Text("¡Bienvenido a MiPomodoro!")
                                .font(.title) // Un poco más grande
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)
                            Text("Elige tu estilo de trabajo")
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal)
                        
                        // 5. Espaciado dinámico
                        Spacer()
                        
                        // 6. SECCIÓN ESTILOS (ScrollView horizontal)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 20) {
                                ForEach(availableStyles, id: \.name) { style in
                                    StyleCardView(style: style, isSelected: model.currentStyle.name == style.name)
                                        .onTapGesture {
                                            model.currentStyle = style
                                        }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        .frame(height: 180) // Altura fija para el scroll
                        
                        // 7. Espaciado dinámico
                        Spacer()
                        
                        // 8. SECCIÓN BOTONES (Y Selector)
                        VStack(spacing: 15) {
                            if showTimeSelector {
                                // --- SELECTOR DE TIEMPO ---
                                VStack(spacing: 15) {
                                    Text("¿Cuánto tiempo vas a dedicar?")
                                        .font(.caption).fontWeight(.bold).foregroundColor(.blue).textCase(.uppercase)
                                    
                                    HStack(spacing: 30) {
                                        Button(action: { if model.totalSessionTime > 15 { model.totalSessionTime -= 15 } }) {
                                            Image(systemName: "minus.circle.fill").font(.largeTitle)
                                        }
                                        
                                        // Formato inteligente: 1h, 1h 15min...
                                        Text(formatMinutes(model.totalSessionTime))
                                            .font(.title2).fontWeight(.black).frame(width: 150)
                                        
                                        Button(action: { if model.totalSessionTime < 480 { model.totalSessionTime += 15 } }) {
                                            Image(systemName: "plus.circle.fill").font(.largeTitle)
                                        }
                                    }
                                    
                                    Button(action: {
                                        model.startDefinedSession(totalMinutes: model.totalSessionTime, style: model.currentStyle)
                                        showTimeSelector = false
                                    }) {
                                        Text("Empezar Sesión de \(formatMinutes(model.totalSessionTime))")
                                            .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                                            .background(Color.blue).cornerRadius(15)
                                    }
                                    
                                    Button("Cancelar") { withAnimation { showTimeSelector = false } }
                                        .foregroundColor(.gray).font(.subheadline)
                                }
                                .padding().background(Color.gray.opacity(0.05)).cornerRadius(25)
                                .transition(.scale.combined(with: .opacity))
                                
                            } else {
                                // --- BOTONES PRINCIPALES ---
                                Button(action: { model.startInfiniteLoop() }) {
                                    Label("Ciclo Infinito (\(model.currentStyle.name))", systemImage: "infinity")
                                        .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                                        .background(Color.orange).cornerRadius(15)
                                }
                                
                                Button(action: { withAnimation(.spring()) { showTimeSelector = true } }) {
                                    Label("Tiempo Definido...", systemImage: "timer")
                                        .font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding()
                                        .background(Color.blue).cornerRadius(15)
                                }
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // 9. Espacio inferior suave
                        Spacer(minLength: 20)
                    }
                    // Importante: Quitamos el Spacer() del final y el padding global superior
                    .navigationBarHidden(true)
                    
                case .work, .breakTime:
                    TimerView(model: model)
                    
                case .finished:
                    FinishedView(model: model)
                }
            }
        }
        .alert("¡Trabajo Completado!", isPresented: $model.showWorkFinishedAlert) {
            Button("2 Minutos Extra", action: { model.snoozeWork() })
            Button("Empezar Descanso", action: { model.startBreak() })
            Button("Cancelar", role: .cancel, action: { model.stopTimer() })
        } message: {
            Text("¿Qué quieres hacer ahora?")
        }
    }
    
    // Función auxiliar para formato inteligente (1h, 1h 15min...)
    func formatMinutes(_ totalMinutes: Int) -> String {
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)min" : "\(hours)h"
        } else {
            return "\(minutes)min"
        }
    }
}

// =========================================
// --- SUBVISTAS (Permanecen igual) ---
// =========================================

struct TimerView: View {
    @ObservedObject var model: PomodoroModel
    var body: some View {
        VStack(spacing: 30) {
            Text(model.mode == .work ? "Trabajo" : "Descanso")
                .font(.headline).padding(.horizontal, 15).padding(.vertical, 8)
                .background(model.mode == .work ? Color.orange.opacity(0.1) : Color.blue.opacity(0.1))
                .foregroundColor(model.mode == .work ? Color.orange : Color.blue).cornerRadius(10)
            
            Text(formatSeconds(model.timeRemaining))
                .font(.system(size: 90, weight: .bold, design: .monospaced))
                .foregroundColor(model.mode == .work ? .orange : .blue)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: { model.isActive ? model.pauseTimer() : model.resumeTimer() }) {
                    Image(systemName: model.isActive ? "pause.fill" : "play.fill")
                        .font(.title).foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(model.mode == .work ? Color.orange : Color.blue).clipShape(Circle())
                }
                
                Button(action: { model.resetToMenu() }) {
                    Image(systemName: "house.fill")
                        .font(.headline).foregroundColor(.gray)
                        .frame(width: 50, height: 50)
                        .background(Color.gray.opacity(0.1)).clipShape(Circle())
                }
            }
            .padding(.bottom, 50)
        }
        .padding(.top, 60)
    }
    
    func formatSeconds(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}

struct FinishedView: View {
    @ObservedObject var model: PomodoroModel
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 80)).foregroundColor(.green)
            Text("¡Sesión Terminada!").font(.largeTitle).fontWeight(.bold)
            Button("Volver al Menú") { model.resetToMenu() }
                .buttonStyle(.borderedProminent).tint(.green)
        }
    }
}

struct StyleCardView: View {
    let style: WorkStyle
    let isSelected: Bool
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: style.icon).font(.system(size: 40)).foregroundColor(isSelected ? .white : .orange)
            Text(style.name).font(.headline).foregroundColor(isSelected ? .white : .primary)
            VStack(alignment: .leading, spacing: 4) {
                HStack { Image(systemName: "brain.head.profile"); Text("\(style.workMinutes)m") }
                HStack { Image(systemName: "cup.and.saucer.fill"); Text("\(style.breakMinutes)m") }
            }
            .font(.caption).foregroundColor(isSelected ? .white.opacity(0.8) : .gray)
        }
        .padding().frame(width: 150, height: 160)
        .background(isSelected ? Color.orange : Color.orange.opacity(0.05))
        .cornerRadius(20)
    }
}

struct InfoTag: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 6) { Image(systemName: icon); Text(text) }
        .font(.subheadline).padding(.horizontal, 12).padding(.vertical, 6)
        .background(Color.gray.opacity(0.1)).cornerRadius(8)
    }
}
