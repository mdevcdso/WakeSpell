//
//  ViewController.swift
//  WakeSpell
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var alarmLabel: UILabel!
    @IBOutlet weak var datePicker: UIDatePicker!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.updateAlarmLabel()
    }

    @IBAction func touchSave() {
        let time = Calendar.current.dateComponents([.hour, .minute], from: self.datePicker.date)
        guard let hour = time.hour, let minute = time.minute else {
            return
        }
        let alarm = String(format: "%02d:%02d", hour, minute)
        AlarmStore.save(alarm)
        self.updateAlarmLabel()
        WatchSession.shared.sendAlarm(alarm)
        // TODO: envoyer aussi l'alarme à l'API, qui fera sonner l'ESP32
    }

    func updateAlarmLabel() {
        if let alarm = AlarmStore.alarm() {
            self.alarmLabel.text = "Alarme à \(alarm)"
        } else {
            self.alarmLabel.text = "Aucune alarme"
        }
    }
}
