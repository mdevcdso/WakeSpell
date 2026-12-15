//
//  Battle.swift
//  WakeSpell
//

import Foundation

// Le combat contre le boss : aucune dépendance à WatchKit ni à Core Motion
class Battle {
    static let maxLife = 100
    static let damage = 20

    private(set) var life = Battle.maxLife
    private(set) var spell: Spell
    private let startDate = Date()
    private var endDate: Date?

    var isWon: Bool {
        return self.life == 0
    }

    var elapsedTime: Int {
        return Int((self.endDate ?? Date()).timeIntervalSince(self.startDate))
    }

    init() {
        self.spell = Spell.allCases.randomElement()!
    }

    // Le sort demandé a réussi : le boss perd de la vie et un nouveau sort est tiré
    func castSpell() {
        guard !self.isWon else {
            return
        }
        self.life = max(0, self.life - Battle.damage)
        if self.isWon {
            self.endDate = Date()
        } else {
            self.spell = Spell.allCases.randomElement()!
        }
    }
}
