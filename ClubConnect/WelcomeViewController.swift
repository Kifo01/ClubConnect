//
//  WelcomeViewController.swift
//  ClubConnect
//
//  Created by Virgil on 10/10/26.
//

import UIKit
import PhotosUI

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
    @IBOutlet weak var profileImageView: UIImageView!

    private var photoURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile-photo.jpg")
    }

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
        if let photo = UIImage(contentsOfFile: photoURL.path) {
            profileImageView.image = photo
        }
    }

    @IBAction func choosePhotoTapped(_ sender: UIButton) {
        var configuration = PHPickerConfiguration()
        configuration.selectionLimit = 1
        configuration.filter = .images
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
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

extension WelcomeViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
        provider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
            guard let self = self, let image = object as? UIImage else {
                if let error = error { print("Photo load failed: \(error.localizedDescription)") }
                return
            }
            DispatchQueue.main.async {
                self.profileImageView.image = image
                if let data = image.jpegData(compressionQuality: 0.8) {
                    do {
                        try data.write(to: self.photoURL, options: .atomic)
                    } catch {
                        print("Photo save failed: \(error.localizedDescription)")
                    }
                }
            }
        }
    }
}
