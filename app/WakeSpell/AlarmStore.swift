//
//  AlarmStore.swift
//  WakeSpell
//

import Foundation

// L'heure de l'alarme, au format "07:30"
class AlarmStore {
    static let key = "alarm"

    static func alarm() -> String? {
        return UserDefaults.standard.string(forKey: key)
    }

    static func save(_ alarm: String) {
        UserDefaults.standard.set(alarm, forKey: key)
    }
}
