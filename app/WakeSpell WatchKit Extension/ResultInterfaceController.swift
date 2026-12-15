//
//  ResultInterfaceController.swift
//  WakeSpell
//

import WatchKit
import Foundation

class ResultInterfaceController: WKInterfaceController {

    @IBOutlet weak var timeLabel: WKInterfaceLabel!

    override func awake(withContext context: Any?) {
        guard let battle = context as? Battle else {
            return
        }
        self.timeLabel.setText("\(battle.elapsedTime)s")
    }

    @IBAction func handleClose() {
        self.popToRootController()
    }
}
