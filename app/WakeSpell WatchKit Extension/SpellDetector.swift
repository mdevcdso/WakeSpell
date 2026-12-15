//
//  SpellDetector.swift
//  WakeSpell
//

import Foundation
import CoreMotion

// Reconnaît le geste du sort demandé avec l'accéléromètre et le gyroscope
class SpellDetector {
    // Seuils de départ, à calibrer sur une vraie montre
    static let punchAcceleration = 1.5  // en g, sans la gravité
    static let twistSpeed = 8.0         // en rad/s, autour de l'avant-bras
    static let flatGravity = 0.4        // avant-bras à l'horizontale en dessous
    static let verticalGravity = 0.85   // avant-bras à la verticale au-dessus

    private let motionManager = CMMotionManager()
    private var wasFlat = false

    // Toujours faux dans le simulateur, qui n'a pas de capteurs
    var isAvailable: Bool {
        return self.motionManager.isDeviceMotionAvailable
    }

    func start(spell: Spell, onCast: @escaping () -> Void) {
        self.stop()
        guard self.isAvailable else {
            return
        }
        self.wasFlat = false
        self.motionManager.deviceMotionUpdateInterval = 1.0 / 50.0
        self.motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self = self, let motion = motion, self.recognizes(spell, in: motion) else {
                return
            }
            self.stop()
            onCast()
        }
    }

    func stop() {
        if self.motionManager.isDeviceMotionActive {
            self.motionManager.stopDeviceMotionUpdates()
        }
    }

    // L'axe x de la montre suit l'avant-bras
    private func recognizes(_ spell: Spell, in motion: CMDeviceMotion) -> Bool {
        switch spell {
        case .lightning:
            let a = motion.userAcceleration
            return (a.x * a.x + a.y * a.y + a.z * a.z).squareRoot() > SpellDetector.punchAcceleration
        case .tornado:
            return abs(motion.rotationRate.x) > SpellDetector.twistSpeed
        case .shield:
            let tilt = abs(motion.gravity.x)
            if tilt < SpellDetector.flatGravity {
                self.wasFlat = true
            }
            return self.wasFlat && tilt > SpellDetector.verticalGravity
        }
    }
}
