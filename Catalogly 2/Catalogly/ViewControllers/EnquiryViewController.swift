import UIKit

final class EnquiryViewController: UIViewController {

    private static let imageCache = NSCache<NSURL, UIImage>()

    private enum Row: Int, CaseIterable {
        case fullName
        case email
        case phone
        case quantity
        case message
    }

    private let product: Product

    private let productCardView = UIView()
    private let productImageView = UIImageView()
    private let productTitleLabel = UILabel()
    private let productPriceLabel = UILabel()
    private let productTagLabel = UILabel()

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let submitButton = UIButton(type: .system)
    private let responseLabel = UILabel()

    private var imageTask: URLSessionDataTask?

    private var fullName: String = ""
    private var email: String = ""
    private var phone: String = ""
    private var quantity: Int = 1
    private var message: String = ""
    private var enquiryRecipient: String { AppSecrets.enquiryRecipientEmail }

    init(product: Product) {
        self.product = product
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        imageTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = DesignLayout.Theme.screenBackground
        title = DesignLayout.Text.Common.enquiry
        setupProductCard()
        setupTableView()
        setupBottomBar()
        populateProductCard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DesignLayout.applyNavigationBarTheme(navigationController)
    }

    private func setupProductCard() {
        productCardView.translatesAutoresizingMaskIntoConstraints = false
        productCardView.backgroundColor = DesignLayout.Theme.cardBackground
        productCardView.layer.cornerRadius = DesignLayout.Metric.Enquiry.submitCornerRadius
        view.addSubview(productCardView)

        productImageView.translatesAutoresizingMaskIntoConstraints = false
        productImageView.contentMode = .scaleAspectFill
        productImageView.clipsToBounds = true
        productImageView.layer.cornerRadius = DesignLayout.Metric.defaultCornerRadius
        productImageView.backgroundColor = DesignLayout.Theme.mutedBackground
        productCardView.addSubview(productImageView)

        productTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        productTitleLabel.font = DesignLayout.Font.bold(30)
        productTitleLabel.numberOfLines = 2
        productCardView.addSubview(productTitleLabel)

        productPriceLabel.translatesAutoresizingMaskIntoConstraints = false
        productPriceLabel.font = DesignLayout.Font.bold(22)
        productCardView.addSubview(productPriceLabel)

        productTagLabel.translatesAutoresizingMaskIntoConstraints = false
        productTagLabel.font = DesignLayout.Font.semibold(14)
        productTagLabel.textColor = DesignLayout.Theme.enquiryTagText
        productTagLabel.backgroundColor = DesignLayout.Theme.enquiryTagBackground
        productTagLabel.layer.cornerRadius = DesignLayout.Metric.Enquiry.tagCornerRadius
        productTagLabel.layer.masksToBounds = true
        productTagLabel.textAlignment = .center
        productTagLabel.setContentHuggingPriority(.required, for: .horizontal)
        productCardView.addSubview(productTagLabel)

        NSLayoutConstraint.activate([
            productCardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: DesignLayout.Metric.Enquiry.cardTop),
            productCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DesignLayout.Metric.Enquiry.cardHorizontalInset),
            productCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.cardHorizontalInset),
            productCardView.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.cardHeight),

            productImageView.leadingAnchor.constraint(equalTo: productCardView.leadingAnchor, constant: DesignLayout.Metric.Enquiry.imageLeading),
            productImageView.centerYAnchor.constraint(equalTo: productCardView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.imageSize),
            productImageView.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.imageSize),

            productTitleLabel.topAnchor.constraint(equalTo: productCardView.topAnchor, constant: DesignLayout.Metric.Enquiry.titleTop),
            productTitleLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: DesignLayout.Metric.Enquiry.titleSideInset),
            productTitleLabel.trailingAnchor.constraint(equalTo: productCardView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.titleSideInset),

            productPriceLabel.leadingAnchor.constraint(equalTo: productTitleLabel.leadingAnchor),
            productPriceLabel.bottomAnchor.constraint(equalTo: productCardView.bottomAnchor, constant: -DesignLayout.Metric.Enquiry.titleTop),

            productTagLabel.leadingAnchor.constraint(equalTo: productPriceLabel.trailingAnchor, constant: DesignLayout.Metric.Enquiry.tagLeadingFromPrice),
            productTagLabel.centerYAnchor.constraint(equalTo: productPriceLabel.centerYAnchor),
            productTagLabel.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.tagHeight),
            productTagLabel.trailingAnchor.constraint(lessThanOrEqualTo: productCardView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.tagTrailingInset)
        ])
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = DesignLayout.Theme.clear
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.register(EnquiryTextFieldCell.self, forCellReuseIdentifier: EnquiryTextFieldCell.reuseIdentifier)
        tableView.register(EnquiryQuantityCell.self, forCellReuseIdentifier: EnquiryQuantityCell.reuseIdentifier)
        tableView.register(EnquiryMessageCell.self, forCellReuseIdentifier: EnquiryMessageCell.reuseIdentifier)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: productCardView.bottomAnchor, constant: DesignLayout.Metric.Enquiry.tableTop),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupBottomBar() {
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        submitButton.setTitle(DesignLayout.Text.Enquiry.submit, for: .normal)
        submitButton.titleLabel?.font = DesignLayout.Font.bold(22)
        submitButton.backgroundColor = DesignLayout.Theme.primary
        submitButton.setTitleColor(DesignLayout.Theme.onPrimary, for: .normal)
        submitButton.layer.cornerRadius = DesignLayout.Metric.Enquiry.submitCornerRadius
        submitButton.addTarget(self, action: #selector(didTapSubmit), for: .touchUpInside)
        view.addSubview(submitButton)

        responseLabel.translatesAutoresizingMaskIntoConstraints = false
        responseLabel.font = DesignLayout.Font.medium(14)
        responseLabel.textColor = DesignLayout.Theme.secondaryText
        responseLabel.text = DesignLayout.Text.Enquiry.responseSla
        responseLabel.textAlignment = .center
        view.addSubview(responseLabel)

        NSLayoutConstraint.activate([
            submitButton.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: DesignLayout.Metric.Enquiry.submitTop),
            submitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DesignLayout.Metric.Enquiry.submitSideInset),
            submitButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.submitSideInset),
            submitButton.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.submitHeight),

            responseLabel.topAnchor.constraint(equalTo: submitButton.bottomAnchor, constant: DesignLayout.Metric.Enquiry.responseTop),
            responseLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            responseLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -DesignLayout.Metric.Enquiry.responseBottom)
        ])
    }

    private func populateProductCard() {
        productTitleLabel.text = product.title
        productPriceLabel.text = String(format: "$%.2f", product.price)
        productTagLabel.text = "  \(displayCategory(product.category))  "
        loadImage(from: product.image)
    }

    private func displayCategory(_ raw: String) -> String {
        switch raw.lowercased() {
        case "men's clothing": return "Men"
        case "women's clothing": return "Women"
        default: return raw.capitalized
        }
    }

    @objc private func didTapSubmit() {
        view.endEditing(true)

        guard !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showAlert(message: DesignLayout.Text.Enquiry.fullNameRequired)
            return
        }

        guard isValidEmail(email) else {
            showAlert(message: DesignLayout.Text.Enquiry.emailInvalid)
            return
        }

        guard isValidPhone(phone) else {
            showAlert(message: DesignLayout.Text.Enquiry.phoneInvalid)
            return
        }

        openMailComposer()
    }

    private func openMailComposer() {
        let subject = "\(DesignLayout.Text.Enquiry.subjectPrefix) \(product.title)"
        let body = """
        Hello,

        I would like to enquire about the following product.

        Product Details:
        - Name: \(product.title)
        - Price: \(String(format: "$%.2f", product.price))
        - Category: \(product.category)
        - Rating: \(String(format: "%.1f", product.rating.rate)) (\(product.rating.count) reviews)
        - Quantity: \(quantity)

        Customer Details:
        - Full Name: \(fullName)
        - Email: \(email)
        - Phone: \(phone)

        Message / Special Requirements:
        \(message.isEmpty ? "N/A" : message)
        """

        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        let encodedRecipient = enquiryRecipient.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        if let gmailURL = URL(string: "googlegmail://co?to=\(encodedRecipient)&subject=\(encodedSubject)&body=\(encodedBody)") {
            UIApplication.shared.open(gmailURL, options: [:]) { [weak self] success in
                guard !success else { return }
                self?.openMailToFallback(to: encodedRecipient, subject: encodedSubject, body: encodedBody)
            }
            return
        }

        openMailToFallback(to: encodedRecipient, subject: encodedSubject, body: encodedBody)
    }

    private func openMailToFallback(to: String, subject: String, body: String) {
        if let mailtoURL = URL(string: "mailto:\(to)?subject=\(subject)&body=\(body)") {
            UIApplication.shared.open(mailtoURL)
        }
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: DesignLayout.Text.Common.validation, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: DesignLayout.Text.Common.ok, style: .default))
        present(alert, animated: true)
    }

    private func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        return NSPredicate(format: "SELF MATCHES %@", pattern).evaluate(with: trimmed)
    }

    private func isValidPhone(_ phone: String) -> Bool {
        let digits = phone.filter { $0.isNumber }
        return digits.count >= 10 && digits.count <= 15
    }

    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }

        if let cached = Self.imageCache.object(forKey: url as NSURL) {
            productImageView.image = cached
            return
        }

        imageTask = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard
                let self,
                let data,
                let image = UIImage(data: data)
            else { return }

            Self.imageCache.setObject(image, forKey: url as NSURL)
            DispatchQueue.main.async {
                self.productImageView.image = image
            }
        }
        imageTask?.resume()
    }
}

extension EnquiryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Row.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let row = Row(rawValue: indexPath.row) else { return UITableViewCell() }

        switch row {
        case .fullName:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: EnquiryTextFieldCell.reuseIdentifier, for: indexPath) as? EnquiryTextFieldCell else {
                return UITableViewCell()
            }
            cell.configure(
                title: DesignLayout.Text.Enquiry.fullNameTitle,
                placeholder: DesignLayout.Text.Enquiry.fullNamePlaceholder,
                text: fullName,
                keyboardType: .default
            )
            cell.onTextChange = { [weak self] text in self?.fullName = text }
            return cell

        case .email:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: EnquiryTextFieldCell.reuseIdentifier, for: indexPath) as? EnquiryTextFieldCell else {
                return UITableViewCell()
            }
            cell.configure(
                title: DesignLayout.Text.Enquiry.emailTitle,
                placeholder: DesignLayout.Text.Enquiry.emailPlaceholder,
                text: email,
                keyboardType: .emailAddress
            )
            cell.onTextChange = { [weak self] text in self?.email = text }
            return cell

        case .phone:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: EnquiryTextFieldCell.reuseIdentifier, for: indexPath) as? EnquiryTextFieldCell else {
                return UITableViewCell()
            }
            cell.configure(
                title: DesignLayout.Text.Enquiry.phoneTitle,
                placeholder: DesignLayout.Text.Enquiry.phonePlaceholder,
                text: phone,
                keyboardType: .phonePad
            )
            cell.onTextChange = { [weak self] text in self?.phone = text }
            return cell

        case .quantity:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: EnquiryQuantityCell.reuseIdentifier, for: indexPath) as? EnquiryQuantityCell else {
                return UITableViewCell()
            }
            cell.configure(quantity: quantity)
            cell.onQuantityChange = { [weak self] value in self?.quantity = value }
            return cell

        case .message:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: EnquiryMessageCell.reuseIdentifier, for: indexPath) as? EnquiryMessageCell else {
                return UITableViewCell()
            }
            cell.configure(text: message)
            cell.onTextChange = { [weak self] text in self?.message = text }
            return cell
        }
    }
}

extension EnquiryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        guard let row = Row(rawValue: indexPath.row) else { return DesignLayout.Metric.Enquiry.rowDefaultHeight }
        switch row {
        case .fullName, .email, .phone:
            return DesignLayout.Metric.Enquiry.rowTextFieldHeight
        case .quantity:
            return DesignLayout.Metric.Enquiry.rowQuantityHeight
        case .message:
            return DesignLayout.Metric.Enquiry.rowMessageHeight
        }
    }
}

private final class EnquiryTextFieldCell: UITableViewCell {

    static let reuseIdentifier = "EnquiryTextFieldCell"

    var onTextChange: ((String) -> Void)?

    private let titleLabel = UILabel()
    private let textFieldContainer = UIView()
    private let textField = UITextField()

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = DesignLayout.Theme.clear

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = DesignLayout.Font.semibold(17)
        contentView.addSubview(titleLabel)

        textFieldContainer.translatesAutoresizingMaskIntoConstraints = false
        textFieldContainer.backgroundColor = DesignLayout.Theme.cardBackground
        textFieldContainer.layer.cornerRadius = DesignLayout.Metric.Enquiry.textCellCornerRadius
        contentView.addSubview(textFieldContainer)

        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.font = DesignLayout.Font.medium(16)
        textField.clearButtonMode = .whileEditing
        textField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        textFieldContainer.addSubview(textField)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignLayout.Metric.Enquiry.textCellTitleTop),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.Enquiry.textCellSideInset),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.textCellSideInset),

            textFieldContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: DesignLayout.Metric.Enquiry.textCellFieldTop),
            textFieldContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.Enquiry.textCellSideInset),
            textFieldContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.textCellSideInset),
            textFieldContainer.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.searchFieldHeight),
            textFieldContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -DesignLayout.Metric.Enquiry.textCellBottomInset),

            textField.leadingAnchor.constraint(equalTo: textFieldContainer.leadingAnchor, constant: DesignLayout.Metric.Enquiry.textCellTextInset),
            textField.trailingAnchor.constraint(equalTo: textFieldContainer.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.textCellTextInset),
            textField.topAnchor.constraint(equalTo: textFieldContainer.topAnchor),
            textField.bottomAnchor.constraint(equalTo: textFieldContainer.bottomAnchor)
        ])
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onTextChange = nil
    }

    func configure(title: String, placeholder: String, text: String, keyboardType: UIKeyboardType) {
        titleLabel.text = title
        textField.placeholder = placeholder
        textField.text = text
        textField.keyboardType = keyboardType
    }

    @objc private func textChanged() {
        onTextChange?(textField.text ?? "")
    }
}

private final class EnquiryQuantityCell: UITableViewCell {

    static let reuseIdentifier = "EnquiryQuantityCell"

    var onQuantityChange: ((Int) -> Void)?

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let stepperContainer = UIStackView()
    private let minusButton = UIButton(type: .system)
    private let plusButton = UIButton(type: .system)
    private let quantityLabel = UILabel()

    private var quantity: Int = 1 {
        didSet {
            quantityLabel.text = "\(quantity)"
            onQuantityChange?(quantity)
        }
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = DesignLayout.Theme.clear

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = DesignLayout.Text.Enquiry.quantityTitle
        titleLabel.font = DesignLayout.Font.semibold(17)
        contentView.addSubview(titleLabel)

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = DesignLayout.Text.Enquiry.quantitySubtitle
        subtitleLabel.font = DesignLayout.Font.regular(15)
        subtitleLabel.textColor = DesignLayout.Theme.secondaryText
        contentView.addSubview(subtitleLabel)

        stepperContainer.translatesAutoresizingMaskIntoConstraints = false
        stepperContainer.axis = .horizontal
        stepperContainer.alignment = .center
        stepperContainer.spacing = DesignLayout.Metric.Enquiry.quantityStepperSpacing
        stepperContainer.backgroundColor = DesignLayout.Theme.cardBackground
        stepperContainer.layer.cornerRadius = DesignLayout.Metric.Enquiry.quantityStepperCornerRadius
        stepperContainer.layoutMargins = UIEdgeInsets(
            top: DesignLayout.Metric.Enquiry.quantityStepperMarginsTopBottom,
            left: DesignLayout.Metric.Enquiry.quantityStepperMarginsLeftRight,
            bottom: DesignLayout.Metric.Enquiry.quantityStepperMarginsTopBottom,
            right: DesignLayout.Metric.Enquiry.quantityStepperMarginsLeftRight
        )
        stepperContainer.isLayoutMarginsRelativeArrangement = true
        contentView.addSubview(stepperContainer)

        configureStepperButton(minusButton, title: "-")
        minusButton.addTarget(self, action: #selector(didTapMinus), for: .touchUpInside)
        stepperContainer.addArrangedSubview(minusButton)

        quantityLabel.font = DesignLayout.Font.bold(22)
        quantityLabel.textAlignment = .center
        quantityLabel.widthAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.quantityLabelWidth).isActive = true
        stepperContainer.addArrangedSubview(quantityLabel)

        configureStepperButton(plusButton, title: "+")
        plusButton.addTarget(self, action: #selector(didTapPlus), for: .touchUpInside)
        stepperContainer.addArrangedSubview(plusButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignLayout.Metric.Enquiry.quantityTitleTop),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.Enquiry.textCellSideInset),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: DesignLayout.Metric.Enquiry.quantitySubtitleTop),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),

            stepperContainer.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stepperContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.quantityTrailingInset),
            stepperContainer.widthAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.quantityStepperWidth),
            stepperContainer.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.quantityStepperHeight)
        ])
    }

    private func configureStepperButton(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignLayout.Font.medium(26)
        button.backgroundColor = DesignLayout.Theme.onPrimary
        button.layer.cornerRadius = DesignLayout.Metric.Enquiry.quantityButtonCornerRadius
        button.widthAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.quantityButtonWidth).isActive = true
        button.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.Enquiry.quantityButtonHeight).isActive = true
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onQuantityChange = nil
    }

    func configure(quantity: Int) {
        self.quantity = max(quantity, 1)
        quantityLabel.text = "\(self.quantity)"
    }

    @objc private func didTapMinus() {
        quantity = max(1, quantity - 1)
    }

    @objc private func didTapPlus() {
        quantity += 1
    }
}

private final class EnquiryMessageCell: UITableViewCell, UITextViewDelegate {

    static let reuseIdentifier = "EnquiryMessageCell"

    var onTextChange: ((String) -> Void)?

    private let titleLabel = UILabel()
    private let textViewContainer = UIView()
    private let textView = UITextView()

    private let placeholder = DesignLayout.Text.Enquiry.messagePlaceholder

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = DesignLayout.Theme.clear

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = DesignLayout.Text.Enquiry.messageTitle
        titleLabel.font = DesignLayout.Font.semibold(17)
        contentView.addSubview(titleLabel)

        textViewContainer.translatesAutoresizingMaskIntoConstraints = false
        textViewContainer.backgroundColor = DesignLayout.Theme.cardBackground
        textViewContainer.layer.cornerRadius = DesignLayout.Metric.Enquiry.messageCornerRadius
        contentView.addSubview(textViewContainer)

        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.delegate = self
        textView.font = DesignLayout.Font.regular(16)
        textView.backgroundColor = DesignLayout.Theme.clear
        textView.textContainerInset = UIEdgeInsets(
            top: DesignLayout.Metric.Enquiry.messageTextInsetTopBottom,
            left: DesignLayout.Metric.Enquiry.messageTextInsetLeftRight,
            bottom: DesignLayout.Metric.Enquiry.messageTextInsetTopBottom,
            right: DesignLayout.Metric.Enquiry.messageTextInsetLeftRight
        )
        textViewContainer.addSubview(textView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: DesignLayout.Metric.Enquiry.messageTitleTop),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.Enquiry.messageSideInset),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.messageSideInset),

            textViewContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: DesignLayout.Metric.Enquiry.messageContainerTop),
            textViewContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: DesignLayout.Metric.Enquiry.messageSideInset),
            textViewContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -DesignLayout.Metric.Enquiry.messageSideInset),
            textViewContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -DesignLayout.Metric.Enquiry.messageBottomInset),

            textView.topAnchor.constraint(equalTo: textViewContainer.topAnchor),
            textView.leadingAnchor.constraint(equalTo: textViewContainer.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: textViewContainer.trailingAnchor),
            textView.bottomAnchor.constraint(equalTo: textViewContainer.bottomAnchor)
        ])

        textView.text = placeholder
        textView.textColor = DesignLayout.Theme.placeholderText
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onTextChange = nil
    }

    func configure(text: String) {
        if text.isEmpty {
            textView.text = placeholder
            textView.textColor = DesignLayout.Theme.placeholderText
        } else {
            textView.text = text
            textView.textColor = DesignLayout.Theme.primaryText
        }
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == DesignLayout.Theme.placeholderText {
            textView.text = ""
            textView.textColor = DesignLayout.Theme.primaryText
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textView.text = placeholder
            textView.textColor = DesignLayout.Theme.placeholderText
            onTextChange?("")
        }
    }

    func textViewDidChange(_ textView: UITextView) {
        onTextChange?(textView.text)
    }
}
