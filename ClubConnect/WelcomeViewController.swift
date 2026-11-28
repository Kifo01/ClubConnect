//
//  WelcomeViewController.swift
//  ClubConnect
//
//  Created by Virgil on 10/10/26.
//

import UIKit

class WelcomeViewController: UIViewController {

    private enum DefaultsKey {
        static let studentName = "studentName"
        static let notificationsEnabled = "notificationsEnabled"
        static let selectedRoleIndex = "selectedRoleIndex"
    }

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var reminderSwitch: UISwitch!
    @IBOutlet weak var roleSegmentedControl: UISegmentedControl!

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "Welcome"
        titleLabel.text = "Campus Club Connect"
        let defaults = UserDefaults.standard
        nameTextField.text = defaults.string(forKey: DefaultsKey.studentName) ?? ""
        reminderSwitch.isOn = defaults.object(forKey: DefaultsKey.notificationsEnabled) == nil
            ? true : defaults.bool(forKey: DefaultsKey.notificationsEnabled)
        let savedRole = defaults.integer(forKey: DefaultsKey.selectedRoleIndex)
        roleSegmentedControl.selectedSegmentIndex = (0..<roleSegmentedControl.numberOfSegments).contains(savedRole) ? savedRole : 0
    }

    @IBAction func joinButtonTapped(_ sender: UIButton) {
        nameTextField.resignFirstResponder()
        saveWelcomeChoices()
        performSegue(withIdentifier: "ShowConfirmationSegue", sender: sender)
    }

    private func saveWelcomeChoices() {
        let defaults = UserDefaults.standard
        defaults.set(nameTextField.text ?? "", forKey: DefaultsKey.studentName)
        defaults.set(reminderSwitch.isOn, forKey: DefaultsKey.notificationsEnabled)
        defaults.set(roleSegmentedControl.selectedSegmentIndex, forKey: DefaultsKey.selectedRoleIndex)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ShowClubListSegue" {
            nameTextField.resignFirstResponder()
            saveWelcomeChoices()
            return
        }
        guard segue.identifier == "ShowConfirmationSegue",
              let confirmationViewController = segue.destination as? ConfirmationViewController else {
            return
        }

        // Keep the confirmation screen safe when the name field is left blank.
        let enteredName = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let studentName = enteredName.isEmpty ? "Club Member" : enteredName
        let selectedRole = roleSegmentedControl.selectedSegmentIndex == 1 ? "Officer" : "Member"

        confirmationViewController.studentName = studentName
        confirmationViewController.wantsReminders = reminderSwitch.isOn
        confirmationViewController.selectedRole = selectedRole
    }
}
