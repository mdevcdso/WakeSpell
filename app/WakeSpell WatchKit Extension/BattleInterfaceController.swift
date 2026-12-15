//
//  BattleInterfaceController.swift
//  WakeSpell
//

import WatchKit
import Foundation

class BattleInterfaceController: WKInterfaceController {

    @IBOutlet weak var lifeLabel: WKInterfaceLabel!
    @IBOutlet weak var lifeBar: WKInterfaceGroup!
    @IBOutlet weak var spellLabel: WKInterfaceLabel!
    @IBOutlet weak var instructionLabel: WKInterfaceLabel!
    @IBOutlet weak var castButton: WKInterfaceButton!

    let battle = Battle()
    let detector = SpellDetector()
    var isActive = false

    override func awake(withContext context: Any?) {
        // Sans capteurs (simulateur), un bouton remplace les gestes
        self.castButton.setHidden(self.detector.isAvailable)
        self.updateView()
    }

    override func willActivate() {
        self.isActive = true
        self.waitForSpell()
    }

    override func didDeactivate() {
        self.isActive = false
        self.detector.stop()
    }

    func waitForSpell() {
        guard self.isActive, !self.battle.isWon else {
            return
        }
        self.detector.start(spell: self.battle.spell) { [weak self] in
            self?.castSpell()
        }
    }

    func castSpell() {
        guard !self.battle.isWon else {
            return
        }
        self.battle.castSpell()
        self.updateView()
        if self.battle.isWon {
            WKInterfaceDevice.current().play(.success)
            self.pushController(withName: "Result", context: self.battle)
            return
        }
        WKInterfaceDevice.current().play(.click)
        // Petite pause pour que la fin du geste ne valide pas le sort suivant
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.waitForSpell()
        }
    }

    func updateView() {
        self.lifeLabel.setText("Boss : \(self.battle.life) PV")
        self.lifeBar.setRelativeWidth(CGFloat(self.battle.life) / CGFloat(Battle.maxLife), withAdjustment: 0)
        self.spellLabel.setText(self.battle.spell.name)
        self.instructionLabel.setText(self.battle.spell.instruction)
    }

    @IBAction func touchCast() {
        self.castSpell()
    }
}
