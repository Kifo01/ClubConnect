import UIKit

final class ClubCell: UITableViewCell {
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var clubNameLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!

    func configure(with club: Club) {
        iconView.image = UIImage(systemName: club.iconName ?? "person.3")
        clubNameLabel.text = club.name
        categoryLabel.text = club.category
    }
}
