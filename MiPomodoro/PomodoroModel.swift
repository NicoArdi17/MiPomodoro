import Foundation
import Combine // Importante para que funcione @Published

// 1. Definimos los Estilos de Trabajo
struct WorkStyle {
    let name: String
    let workMinutes: Int
    let breakMinutes: Int
    let icon: String
    
    // Calculamos duración del ciclo (trabajo + descanso) en segundos
    var cycleDuration: Int {
        return (workMinutes + breakMinutes) * 60
    }
}

// 2. Creamos los presets disponibles
let availableStyles = [
    WorkStyle(name: "Sprint", workMinutes: 15, breakMinutes: 3, icon: "hare"),
    WorkStyle(name: "Clásico", workMinutes: 25, breakMinutes: 5, icon: "timer"),
    WorkStyle(name: "Profundo", workMinutes: 50, breakMinutes: 10, icon: "brain")
]

// 3. Estados de la App (Asegurándonos de incluir 'finished')
enum AppMode {
    case welcome
    case work
    case breakTime
    case finished // <--- Este es el que te daba error antes
}

class PomodoroModel: ObservableObject {
    
    // Configuración básica
    let snoozeDuration = 2 * 60
    
    // Variables reactivas (@Published)
    @Published var timeRemaining: Int = 1500
    @Published var isActive: Bool = false
    @Published var mode: AppMode = .welcome
    @Published var showWorkFinishedAlert: Bool = false
    
    // Variables para el modo definido
    @Published var totalSessionTime: Int = 60
    @Published var currentStyle: WorkStyle = availableStyles[1]
    @Published var cyclesRemaining: Int = 0
    
    private var timer: Timer?
    
    // --- LÓGICA DE INICIO ---
    
    // Opción A: Ciclo Infinito
    func startInfiniteLoop() {
        cyclesRemaining = -1 // -1 indica infinito
        startCycle(isWork: true)
    }
    
    // Opción B: Tiempo Definido
    func startDefinedSession(totalMinutes: Int, style: WorkStyle) {
        let totalSeconds = totalMinutes * 60
        let cycleSeconds = style.cycleDuration
        
        // Calculamos cuántos ciclos caben (mínimo 1)
        self.cyclesRemaining = max(1, totalSeconds / cycleSeconds)
        self.currentStyle = style
        
        print("Iniciando: \(cyclesRemaining) ciclos de estilo \(style.name)")
        startCycle(isWork: true)
    }
    
    // --- MOTOR DEL TIMER ---
    
    private func startCycle(isWork: Bool) {
        mode = isWork ? .work : .breakTime
        // Cargamos el tiempo correspondiente al estilo elegido
        timeRemaining = (isWork ? currentStyle.workMinutes : currentStyle.breakMinutes) * 60
        startTimer()
    }
    
    func startTimer() {
        isActive = true
        timer?.invalidate() // Matamos timer anterior si existe
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.handleTimerEnd()
            }
        }
    }
    
    private func handleTimerEnd() {
        stopTimer()
        
        if mode == .work {
            // Fin del trabajo: preguntamos o seguimos
            showWorkFinishedAlert = true
            
        } else if mode == .breakTime {
            // Fin del descanso
            if cyclesRemaining == -1 {
                // Modo infinito -> Sigue trabajando
                startCycle(isWork: true)
            } else if cyclesRemaining > 1 {
                // Quedan ciclos -> Restamos uno y a trabajar
                cyclesRemaining -= 1
                startCycle(isWork: true)
            } else {
                // No quedan ciclos -> Se acabó todo
                mode = .finished
            }
        }
    }
    
    // --- CONTROLES MANUALES ---
    
    func stopTimer() {
        isActive = false
        timer?.invalidate()
        timer = nil
    }
    
    func pauseTimer() {
        stopTimer()
    }
    
    func resumeTimer() {
        startTimer()
    }
    
    func snoozeWork() {
        // Añadir 2 min extra
        timeRemaining = snoozeDuration
        startTimer()
    }
    
    func startBreak() {
        // Forzamos el inicio de un descanso (usando el tiempo del estilo actual)
        startCycle(isWork: false)
    }
    
    func resetToMenu() {
        stopTimer()
        mode = .welcome
    }
}
