//
//  WatchSession.swift
//  WakeSpell
//

import Foundation
import WatchConnectivity

// Activée dans AppDelegate : iOS peut lancer l'app en arrière-plan pour répondre à la montre
class WatchSession: NSObject {
    static let shared = WatchSession()

    func activate() {
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    // Si la montre n'est pas joignable, elle demandera l'alarme à sa prochaine ouverture
    func sendAlarm(_ alarm: String) {
        let session = WCSession.default
        guard session.activationState == .activated, session.isReachable else {
            return
        }
        session.sendMessage(["action": "alarm", "alarm": alarm], replyHandler: nil) { error in
            print(error)
        }
    }
}

extension WatchSession: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {

    }

    func sessionDidBecomeInactive(_ session: WCSession) {

    }

    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        guard message["action"] as? String == "alarm", let alarm = AlarmStore.alarm() else {
            replyHandler(["status": 1])
            return
        }
        replyHandler(["status": 0, "alarm": alarm])
    }
}
