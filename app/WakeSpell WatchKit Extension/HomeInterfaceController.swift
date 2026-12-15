//
//  HomeInterfaceController.swift
//  WakeSpell
//

import WatchKit
import Foundation

class HomeInterfaceController: WKInterfaceController {

    @IBOutlet weak var alarmLabel: WKInterfaceLabel!

    override func awake(withContext context: Any?) {
        PhoneSession.shared.onAlarmChange = { [weak self] in
            self?.updateAlarmLabel()
        }
        PhoneSession.shared.activate()
    }

    override func willActivate() {
        self.updateAlarmLabel()
        PhoneSession.shared.refreshAlarm()
    }

    func updateAlarmLabel() {
        self.alarmLabel.setText(PhoneSession.shared.alarm ?? "Aucune alarme")
    }

    @IBAction func touchTraining() {
        self.pushController(withName: "Battle", context: nil)
    }
}
