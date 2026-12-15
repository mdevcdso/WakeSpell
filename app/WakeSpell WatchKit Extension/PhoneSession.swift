//
//  PhoneSession.swift
//  WakeSpell
//

import Foundation
import WatchConnectivity

class PhoneSession: NSObject {
    static let shared = PhoneSession()
    static let alarmKey = "alarm"

    var onAlarmChange: (() -> Void)?

    // Dernière alarme connue, au format "07:30" : reste affichée sans l'iPhone
    private(set) var alarm: String? {
        get { return UserDefaults.standard.string(forKey: PhoneSession.alarmKey) }
        set { UserDefaults.standard.set(newValue, forKey: PhoneSession.alarmKey) }
    }

    func activate() {
        let session = WCSession.default
        session.delegate = self
        if session.activationState != .activated {
            session.activate()
        }
    }

    // Demande l'alarme à l'iPhone
    func refreshAlarm() {
        let session = WCSession.default
        guard session.activationState == .activated, session.isReachable else {
            return
        }
        session.sendMessage(["action": "alarm"], replyHandler: { res in
            self.updateAlarm(with: res)
        }, errorHandler: { error in
            print(error)
        })
    }

    private func updateAlarm(with message: [String: Any]) {
        guard let alarm = message["alarm"] as? String else {
            return
        }
        DispatchQueue.main.async {
            self.alarm = alarm
            self.onAlarmChange?()
        }
    }
}

extension PhoneSession: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        self.refreshAlarm()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        self.refreshAlarm()
    }

    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        self.updateAlarm(with: message)
    }
}
