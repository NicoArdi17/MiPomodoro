import SwiftUI

struct ContentView: View {
    @StateObject private var model = PomodoroModel()
    
    @State private var selectedMinutes: Double = 60
    @State private var selectedStyleIndex: Int = 1
    @State private var isConfiguringSession = false
    
    var body: some View {
        ZStack {
            (model.mode == .breakTime ? Color.blue.opacity(0.1) : Color.clear)
                .ignoresSafeArea()
            
            // Usamos GeometryReader para asegurar que el contenido sepa cuánto espacio tiene
            VStack {
                if model.mode == .welcome {
                    welcomeView
                } else if model.mode == .finished {
                    finishedView
                } else {
                    timerView
                }
            }
            .padding()
            .frame(minWidth: 500, minHeight: 450)
            .alert("¡Ciclo completado!", isPresented: $model.showWorkFinishedAlert) {
                Button("Posponer (+2 min)") { model.snoozeWork() }
                Button("Tomar Descanso") { model.startBreak() }
            } message: {
                Text("¿Quieres trabajar un poco más o descansar?")
            }
        }
    }
    
    // --- VISTAS ---
    
    var welcomeView: some View {
        VStack(spacing: 30) {
            Spacer() // Centra verticalmente el contenido de bienvenida
            
            Text("Bienvenido a tu Pomodoro")
                .font(.largeTitle)
                .bold()
            
            if isConfiguringSession {
                configPanelView
            } else {
                mainButtonsView
            }
            
            Spacer()
        }
    }
    
    var configPanelView: some View {
        VStack(spacing: 25) {
            Text("Configura tu sesión").font(.headline)
            VStack {
                Text("Tiempo Total: \(Int(selectedMinutes)) minutos")
                    .font(.title2).monospacedDigit()
                Slider(value: $selectedMinutes, in: 15...240, step: 15).frame(width: 250)
            }
            VStack {
                Text("Estilo de Trabajo").font(.caption).foregroundColor(.secondary)
                Picker("Estilo", selection: $selectedStyleIndex) {
                    ForEach(0..<availableStyles.count, id: \.self) { index in
                        Text(availableStyles[index].name).tag(index)
                    }
                }
                .pickerStyle(.segmented).frame(width: 300)
                let style = availableStyles[selectedStyleIndex]
                Text("\(style.workMinutes) min trabajo / \(style.breakMinutes) min descanso")
                    .font(.caption).foregroundColor(.gray).padding(.top, 5)
            }
            HStack(spacing: 20) {
                Button("Cancelar") { withAnimation { isConfiguringSession = false } }
                    .keyboardShortcut(.cancelAction)
                Button("Comenzar Sesión") {
                    model.startDefinedSession(totalMinutes: Int(selectedMinutes), style: availableStyles[selectedStyleIndex])
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(30)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(20)
        .transition(.scale)
    }
    
    var mainButtonsView: some View {
        HStack(spacing: 20) {
            Button(action: { withAnimation { isConfiguringSession = true } }) {
                VStack {
                    Image(systemName: "clock").font(.largeTitle).padding(.bottom, 5)
                    Text("Tiempo Definido").fontWeight(.medium)
                }
            }
            .buttonStyle(WelcomeButtonStyle(color: .blue))
            
            Button(action: { model.startInfiniteLoop() }) {
                VStack {
                    Image(systemName: "infinity").font(.largeTitle).padding(.bottom, 5)
                    Text("Ciclo Infinito").fontWeight(.medium)
                }
            }
            .buttonStyle(WelcomeButtonStyle(color: .orange))
        }
    }
    
    // --- ESTA ES LA PARTE QUE HEMOS MEJORADO PARA EL LAYOUT FIJO ---
    var timerView: some View {
        VStack {
            // 1. CABECERA (FIJA ARRIBA)
            HStack {
                Button(action: { model.resetToMenu() }) {
                    HStack { Image(systemName: "chevron.left"); Text("Menú") }
                }
                Spacer() // Este Spacer empuja los elementos a los extremos
                if model.cyclesRemaining > 0 {
                    Text("Ciclos restantes: \(model.cyclesRemaining)")
                        .font(.caption).foregroundColor(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                } else if model.cyclesRemaining == -1 {
                    Image(systemName: "infinity").foregroundColor(.secondary)
                }
            }
            .padding(.top, 10) // Pequeño margen superior para que no toque el borde
            
            Spacer() // MUELLE SUPERIOR: Empuja el reloj hacia el centro
            
            // 2. CONTENIDO CENTRAL (ESTADO + RELOJ)
            VStack(spacing: 30) {
                // Estado actual
                VStack(spacing: 10) {
                    Text(model.mode == .work ? "TRABAJO (\(model.currentStyle.name))" : "DESCANSO")
                        .font(.caption).fontWeight(.black).padding(8)
                        .background(model.mode == .work ? Color.orange.opacity(0.2) : Color.blue.opacity(0.2))
                        .cornerRadius(8)
                        .foregroundColor(model.mode == .work ? .orange : .blue)
                    Text(model.mode == .work ? "Mantén el enfoque." : "¡Levántate y estira!")
                        .font(.body).foregroundColor(.secondary)
                }
                
                // Reloj + Arco
                VStack(spacing: -35) {
                    let totalSeconds = Double((model.mode == .work ? model.currentStyle.workMinutes : model.currentStyle.breakMinutes) * 60)
                    let secondsPassed = totalSeconds - Double(model.timeRemaining)
                    let progress = secondsPassed / max(1.0, totalSeconds)
                    
                    DynamicProgressArc(progress: progress, mode: model.mode)
                        .frame(width: 320, height: 160)
                    
                    Text(formatTime(seconds: model.timeRemaining))
                        .font(.system(size: 85, weight: .bold, design: .monospaced))
                }
                .padding(.top, 20)
            }
            
            Spacer() // MUELLE INFERIOR: Empuja el botón hacia abajo
            
            // 3. CONTROLES (FIJO ABAJO CON MARGEN)
            HStack(spacing: 20) {
                Button(action: { model.isActive ? model.pauseTimer() : model.resumeTimer() }) {
                    Text(model.isActive ? "Pausar" : "Reanudar")
                        .font(.title2)
                        .frame(width: 140, height: 50)
                        .background(Color.primary)
                        .foregroundColor(Color(nsColor: .windowBackgroundColor))
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 40) // <--- Aquí está el margen inferior de seguridad que pediste
        }
    }
    
    var finishedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "checkmark.seal.fill").font(.system(size: 80)).foregroundColor(.green)
            Text("¡Sesión Completada!").font(.largeTitle).bold()
            Text("Has cumplido tu objetivo de hoy.").foregroundColor(.secondary)
            Button("Volver al Menú") { model.resetToMenu() }.padding(.top, 20)
            Spacer()
        }
    }
    
    func formatTime(seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }
}

// --- COMPONENTES AUXILIARES ---

struct DynamicProgressArc: View {
    var progress: Double
    var mode: AppMode
    
    let startTrim: CGFloat = 0.15
    let endTrim: CGFloat = 0.85
    
    var gradientColors: [Color] {
        switch mode {
        case .work: return [Color.orange, Color.red]
        case .breakTime: return [Color.cyan, Color.blue]
        default: return [.gray]
        }
    }
    
    var body: some View {
        ZStack {
            Circle()
                .trim(from: startTrim, to: endTrim)
                .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .foregroundColor(Color.gray.opacity(0.2))
                .rotationEffect(Angle(degrees: 90))
            
            let progressTrimEnd = startTrim + ((endTrim - startTrim) * progress)
            
            Circle()
                .trim(from: startTrim, to: progressTrimEnd)
                .stroke(
                    LinearGradient(gradient: Gradient(colors: gradientColors), startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .rotationEffect(Angle(degrees: 90))
                .animation(.linear(duration: 1.0), value: progress)
        }
    }
}

struct WelcomeButtonStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .frame(width: 160, height: 160)
            .background(color.opacity(configuration.isPressed ? 0.7 : 1.0))
            .foregroundColor(.white)
            .cornerRadius(20)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

extension Color {
    init(nsColor: NSColor) {
        self.init(nsColor)
    }
}
