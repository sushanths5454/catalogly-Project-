import UIKit

final class ProductTableViewCell: UITableViewCell {

    static let reuseIdentifier = "ProductTableViewCell"
    private static let imageCache = NSCache<NSURL, UIImage>()

    private let cardView = UIView()
    private let productImageView = UIImageView()
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let ratingContainer = UIView()
    private let ratingLabel = UILabel()
    private var imageTask: URLSessionDataTask?
    private var currentImageURL: String?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        currentImageURL = nil
        productImageView.image = nil
        titleLabel.text = nil
        priceLabel.text = nil
        ratingLabel.text = nil
    }

    func configure(with product: Product) {
        titleLabel.text = product.title
        priceLabel.text = String(format: "$%.2f", product.price)
        ratingLabel.text = String(format: "★ %.1f", product.rating.rate)
        loadImage(from: product.image)
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .secondarySystemBackground
        cardView.layer.cornerRadius = DesignLayout.Metric.cardCornerRadius
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.systemGray5.cgColor
        cardView.layer.masksToBounds = true
        contentView.addSubview(cardView)

        productImageView.translatesAutoresizingMaskIntoConstraints = false
        productImageView.contentMode = .scaleAspectFit
        productImageView.clipsToBounds = true
        productImageView.backgroundColor = .systemBackground
        cardView.addSubview(productImageView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = DesignLayout.Font.semibold(22)
        titleLabel.numberOfLines = 2
        cardView.addSubview(titleLabel)

        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.font = DesignLayout.Font.bold(40)
        priceLabel.numberOfLines = 1
        cardView.addSubview(priceLabel)

        ratingContainer.translatesAutoresizingMaskIntoConstraints = false
        ratingContainer.backgroundColor = DesignLayout.Theme.ratingGreen
        ratingContainer.layer.cornerRadius = 6
        ratingContainer.layer.masksToBounds = true
        cardView.addSubview(ratingContainer)

        ratingLabel.translatesAutoresizingMaskIntoConstraints = false
        ratingLabel.font = DesignLayout.Font.bold(15)
        ratingLabel.textColor = .white
        ratingContainer.addSubview(ratingLabel)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignLayout.Metric.sm),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.lg),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.lg),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -DesignLayout.Metric.sm),

            productImageView.topAnchor.constraint(equalTo: cardView.topAnchor),
            productImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
            productImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
            productImageView.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.productImageHeight),

            titleLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: DesignLayout.Metric.md),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -DesignLayout.Metric.md),

            priceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            priceLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            priceLabel.trailingAnchor.constraint(lessThanOrEqualTo: cardView.trailingAnchor, constant: -DesignLayout.Metric.md),

            ratingContainer.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 10),
            ratingContainer.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            ratingContainer.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -DesignLayout.Metric.md),

            ratingLabel.topAnchor.constraint(equalTo: ratingContainer.topAnchor, constant: 4),
            ratingLabel.leadingAnchor.constraint(equalTo: ratingContainer.leadingAnchor, constant: 8),
            ratingLabel.trailingAnchor.constraint(equalTo: ratingContainer.trailingAnchor, constant: -8),
            ratingLabel.bottomAnchor.constraint(equalTo: ratingContainer.bottomAnchor, constant: -4)
        ])
    }

    private func loadImage(from urlString: String) {
        currentImageURL = urlString
        guard let url = URL(string: urlString) else { return }

        if let cachedImage = Self.imageCache.object(forKey: url as NSURL) {
            productImageView.image = cachedImage
            return
        }

        imageTask = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard
                let self,
                let data,
                let image = UIImage(data: data)
            else {
                return
            }

            Self.imageCache.setObject(image, forKey: url as NSURL)
            DispatchQueue.main.async {
                guard self.currentImageURL == urlString else { return }
                self.productImageView.image = image
            }
        }
        imageTask?.resume()
    }
}
