import UIKit
import CoreData

final class ClubListViewController: UITableViewController {
    private var clubs: [Club] = []
    private var selectedClub: Club?

    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Campus Clubs"
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addClub))
        loadClubs()
        if clubs.isEmpty {
            seedClubs()
            loadClubs()
        }
    }

    private func loadClubs() {
        let request: NSFetchRequest<Club> = Club.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        do {
            clubs = try context.fetch(request)
            tableView.reloadData()
        } catch {
            showError("Could not load clubs: \(error.localizedDescription)")
        }
    }

    private func seedClubs() {
        // Seed only an empty store so relaunches cannot duplicate the sample records.
        let samples = [
            ("Art Circle", "Arts", "paintpalette"),
            ("Code Society", "Technology", "chevron.left.forwardslash.chevron.right"),
            ("Green Team", "Environment", "leaf"),
            ("Sports Club", "Athletics", "figure.run")
        ]
        for (name, category, iconName) in samples {
            let club = Club(context: context)
            club.name = name
            club.category = category
            club.iconName = iconName
        }
        saveClubs()
    }

    private func saveClubs() {
        do {
            try context.save()
        } catch {
            context.rollback()
            showError("Could not save club: \(error.localizedDescription)")
        }
    }

    @objc private func addClub() {
        let alert = UIAlertController(title: "Add Club", message: "Enter a name and category.", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Club name" }
        alert.addTextField { $0.placeholder = "Category" }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self, weak alert] _ in
            guard let self = self, let fields = alert?.textFields else { return }
            let name = fields[0].text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let category = fields[1].text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !name.isEmpty, !category.isEmpty else {
                self.showError("Enter both a club name and a category.")
                return
            }
            let club = Club(context: self.context)
            club.name = name
            club.category = category
            club.iconName = "person.3"
            self.saveClubs()
            self.loadClubs()
        })
        present(alert, animated: true)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "ClubConnect", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        clubs.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ClubCell", for: indexPath) as! ClubCell
        cell.configure(with: clubs[indexPath.row])
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        selectedClub = clubs[indexPath.row]
        performSegue(withIdentifier: "ShowClubDetailSegue", sender: self)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "ShowClubDetailSegue",
              let detail = segue.destination as? ConfirmationViewController else { return }
        detail.selectedClub = selectedClub
        let defaults = UserDefaults.standard
        let name = defaults.string(forKey: "studentName")?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        detail.studentName = name.isEmpty ? "Club Member" : name
        detail.wantsReminders = defaults.object(forKey: "notificationsEnabled") == nil ? true : defaults.bool(forKey: "notificationsEnabled")
        detail.selectedRole = defaults.integer(forKey: "selectedRoleIndex") == 1 ? "Officer" : "Member"
    }
}
