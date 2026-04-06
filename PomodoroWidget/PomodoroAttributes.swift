//
//  PomodoroAttributes.swift
//  MiPomodoro
//
//  Created by Nicolás Ardila on 03/04/2026.
//

import ActivityKit
import Foundation

struct PomodoroAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endTime: Date
        var modeName: String
        var isWork: Bool
        
        // ¡NUEVAS VARIABLES PARA LA PAUSA!
        var isPaused: Bool
        var pausedTime: String // Ejemplo: "24:59"
    }

    var sessionName: String
}
