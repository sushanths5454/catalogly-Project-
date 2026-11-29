import UIKit

final class ProductDetailViewController: UIViewController {

    private static let imageCache = NSCache<NSURL, UIImage>()
    private let themeColor = DesignLayout.Theme.primary

    private let product: Product
    private var imageTask: URLSessionDataTask?

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let productImageView = UIImageView()
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let ratingLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let colorTitleLabel = UILabel()
    private let colorStackView = UIStackView()
    private let enquiryButton = UIButton(type: .system)
    private var cartBarButtonItem: UIBarButtonItem?

    init(product: Product) {
        self.product = product
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        imageTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = DesignLayout.Text.ProductDetail.title
        setupViews()
        layoutViews()
        configureContent()
        updateCartButtonAppearance()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DesignLayout.applyNavigationBarTheme(navigationController)
        updateCartButtonAppearance()
    }

    private func setupViews() {
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.backButtonDisplayMode = .minimal

        let cartButton = UIBarButtonItem(image: DesignLayout.Image.topCart, style: .plain, target: self, action: #selector(didTapTopCart))
        navigationItem.rightBarButtonItem = cartButton
        cartBarButtonItem = cartButton

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        productImageView.translatesAutoresizingMaskIntoConstraints = false
        productImageView.contentMode = .scaleAspectFit
        productImageView.backgroundColor = .secondarySystemBackground
        productImageView.layer.cornerRadius = 16
        productImageView.clipsToBounds = true
        contentView.addSubview(productImageView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = DesignLayout.Font.bold(34)
        titleLabel.textColor = themeColor
        titleLabel.numberOfLines = 2
        contentView.addSubview(titleLabel)

        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.font = DesignLayout.Font.bold(30)
        contentView.addSubview(priceLabel)

        ratingLabel.translatesAutoresizingMaskIntoConstraints = false
        ratingLabel.font = DesignLayout.Font.semibold(24)
        ratingLabel.textAlignment = .right
        contentView.addSubview(ratingLabel)

        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = DesignLayout.Font.regular(19)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0
        contentView.addSubview(descriptionLabel)

        colorTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        colorTitleLabel.text = DesignLayout.Text.ProductDetail.color
        colorTitleLabel.font = DesignLayout.Font.semibold(30)
        contentView.addSubview(colorTitleLabel)

        colorStackView.translatesAutoresizingMaskIntoConstraints = false
        colorStackView.axis = .horizontal
        colorStackView.alignment = .center
        colorStackView.spacing = 12
        contentView.addSubview(colorStackView)

        addColorSwatches()

        enquiryButton.translatesAutoresizingMaskIntoConstraints = false
        enquiryButton.setTitle(DesignLayout.Text.Common.enquiry, for: .normal)
        enquiryButton.setTitleColor(.white, for: .normal)
        enquiryButton.titleLabel?.font = DesignLayout.Font.semibold(20)
        enquiryButton.backgroundColor = themeColor
        enquiryButton.layer.cornerRadius = DesignLayout.Metric.defaultCornerRadius
        enquiryButton.addTarget(self, action: #selector(didTapEnquiry), for: .touchUpInside)
        view.addSubview(enquiryButton)
    }

    private func layoutViews() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: enquiryButton.topAnchor, constant: -14),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            productImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            productImageView.heightAnchor.constraint(equalToConstant: 420),

            titleLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            priceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
            priceLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),

            ratingLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ratingLabel.centerYAnchor.constraint(equalTo: priceLabel.centerYAnchor),
            ratingLabel.leadingAnchor.constraint(greaterThanOrEqualTo: priceLabel.trailingAnchor, constant: 12),

            descriptionLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 16),
            descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            colorTitleLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 20),
            colorTitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),

            colorStackView.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            colorStackView.centerYAnchor.constraint(equalTo: colorTitleLabel.centerYAnchor),

            contentView.bottomAnchor.constraint(equalTo: colorTitleLabel.bottomAnchor, constant: 24),

            enquiryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DesignLayout.Metric.lg),
            enquiryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DesignLayout.Metric.lg),
            enquiryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -DesignLayout.Metric.md),
            enquiryButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    private func configureContent() {
        titleLabel.text = product.title
        priceLabel.text = String(format: "$%.2f", product.price)
        ratingLabel.text = ratingText(for: product.rating.rate)
        descriptionLabel.text = product.description
        loadImage(from: product.image)
    }

    private func ratingText(for rate: Double) -> String {
        let fullStars = Int(rate.rounded(.down))
        let emptyStars = max(0, 5 - fullStars)
        let stars = String(repeating: "★", count: fullStars) + String(repeating: "☆", count: emptyStars)
        return "\(stars)\(String(format: "%.1f", rate))"
    }

    private func addColorSwatches() {
        let colors: [UIColor] = [
            UIColor(white: 0.35, alpha: 1),
            UIColor(red: 0.61, green: 0.42, blue: 0.25, alpha: 1),
            UIColor(red: 0.92, green: 0.87, blue: 0.74, alpha: 1)
        ]

        for (index, color) in colors.enumerated() {
            let swatch = UIView()
            swatch.translatesAutoresizingMaskIntoConstraints = false
            swatch.backgroundColor = color
            swatch.layer.cornerRadius = 11
            swatch.layer.borderColor = UIColor.systemGray4.cgColor
            swatch.layer.borderWidth = index == 0 ? 2 : 1
            colorStackView.addArrangedSubview(swatch)

            NSLayoutConstraint.activate([
                swatch.widthAnchor.constraint(equalToConstant: 22),
                swatch.heightAnchor.constraint(equalToConstant: 22)
            ])
        }
    }

    private func loadImage(from urlString: String) {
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
                self.productImageView.image = image
            }
        }
        imageTask?.resume()
    }

    @objc private func didTapEnquiry() {
        let enquiryViewController = EnquiryViewController(product: product)
        navigationController?.pushViewController(enquiryViewController, animated: true)
    }

    @objc private func didTapTopCart() {
        let wasAdded = CartStore.shared.toggle(product: product)
        updateCartButtonAppearance()
        showToast(message: wasAdded ? DesignLayout.Text.Cart.added : DesignLayout.Text.Cart.removed)
    }

    private func updateCartButtonAppearance() {
        let inCart = CartStore.shared.contains(productID: product.id)
        cartBarButtonItem?.image = inCart ? DesignLayout.Image.topCartSelected : DesignLayout.Image.topCart
        cartBarButtonItem?.tintColor = inCart ? themeColor : .label

        let count = CartStore.shared.cartCount()
        cartBarButtonItem?.accessibilityLabel = count > 0 ? "Cart, \(count) items" : "Cart"
    }

    private func showToast(message: String) {
        let toastLabel = PaddingLabel()
        toastLabel.translatesAutoresizingMaskIntoConstraints = false
        toastLabel.text = message
        toastLabel.textColor = .white
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.85)
        toastLabel.font = DesignLayout.Font.medium(14)
        toastLabel.numberOfLines = 2
        toastLabel.textAlignment = .center
        toastLabel.layer.cornerRadius = 10
        toastLabel.layer.masksToBounds = true
        toastLabel.alpha = 0
        view.addSubview(toastLabel)

        NSLayoutConstraint.activate([
            toastLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toastLabel.bottomAnchor.constraint(equalTo: enquiryButton.topAnchor, constant: -14),
            toastLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            toastLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])

        UIView.animate(withDuration: 0.2) {
            toastLabel.alpha = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            UIView.animate(withDuration: 0.25, animations: {
                toastLabel.alpha = 0
            }, completion: { _ in
                toastLabel.removeFromSuperview()
            })
        }
    }
}

private final class PaddingLabel: UILabel {
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.insetBy(dx: 12, dy: 8))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + 24, height: size.height + 16)
    }
}
