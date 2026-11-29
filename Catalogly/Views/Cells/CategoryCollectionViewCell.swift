import UIKit

final class CategoryCollectionViewCell: UICollectionViewCell {

    static let reuseIdentifier = "CategoryCollectionViewCell"

    private let iconContainer = UIView()
    private let iconLabel = UILabel()
    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconLabel.text = nil
        titleLabel.text = nil
    }

    func configure(title: String, isSelected: Bool) {
        iconLabel.text = String(title.prefix(1)).uppercased()
        titleLabel.text = title

        iconContainer.layer.borderColor = isSelected ? DesignLayout.Theme.primary.cgColor : UIColor.clear.cgColor
        iconContainer.backgroundColor = isSelected ? DesignLayout.Theme.primaryMuted : UIColor.systemGray6
        titleLabel.textColor = isSelected ? DesignLayout.Theme.primary : .label
    }

    private func setupUI() {
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.layer.cornerRadius = DesignLayout.Metric.categoryIconRadius
        iconContainer.layer.borderWidth = 2
        iconContainer.backgroundColor = .systemGray6
        contentView.addSubview(iconContainer)

        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        iconLabel.font = DesignLayout.Font.bold(18)
        iconLabel.textAlignment = .center
        iconLabel.textColor = .label
        iconContainer.addSubview(iconLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = DesignLayout.Font.medium(13)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignLayout.Metric.xs),
            iconContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: DesignLayout.Metric.categoryIconSize),
            iconContainer.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.categoryIconSize),

            iconLabel.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconLabel.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),

            titleLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: DesignLayout.Metric.sm),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.xxs),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.xxs),
            titleLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -DesignLayout.Metric.xs)
        ])
    }
}
