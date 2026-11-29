import UIKit
import Combine

final class HomeViewController: UIViewController {

    private let viewModel: HomeTabViewModel
    private var allProducts: [Product] = []
    private var filteredProducts: [Product] = []
    private var selectedCategory: String?
    private var searchText: String = ""
    private var cancellables = Set<AnyCancellable>()

    private let searchContainer = UIView()
    private let searchTextField = UITextField()
    private let searchButton = UIButton(type: .system)
    private let categoryHeaderView = CategoryHeaderView()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let refreshControl = UIRefreshControl()

    init(viewModel: HomeTabViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = DesignLayout.Text.Common.home
        navigationItem.backButtonDisplayMode = .minimal
        view.backgroundColor = .systemBackground
        setupSearchBar()
        setupCategories()
        setupTableView()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DesignLayout.applyNavigationBarTheme(navigationController)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        resetSearch()
        applyFilters()
    }

    private func setupSearchBar() {
        searchContainer.translatesAutoresizingMaskIntoConstraints = false
        searchContainer.layer.cornerRadius = DesignLayout.Metric.defaultCornerRadius
        searchContainer.layer.borderWidth = 1
        searchContainer.layer.borderColor = UIColor.systemGray4.cgColor
        searchContainer.backgroundColor = .secondarySystemBackground
        view.addSubview(searchContainer)

        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        searchTextField.placeholder = DesignLayout.Text.Common.searchProducts
        searchTextField.returnKeyType = .search
        searchTextField.clearButtonMode = .whileEditing
        searchTextField.delegate = self
        searchTextField.addTarget(self, action: #selector(didChangeSearchText), for: .editingChanged)
        searchContainer.addSubview(searchTextField)

        searchButton.translatesAutoresizingMaskIntoConstraints = false
        searchButton.setImage(DesignLayout.Image.search, for: .normal)
        searchButton.addTarget(self, action: #selector(didTapSearch), for: .touchUpInside)
        searchContainer.addSubview(searchButton)

        NSLayoutConstraint.activate([
            searchContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: DesignLayout.Metric.md),
            searchContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: DesignLayout.Metric.lg),
            searchContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -DesignLayout.Metric.lg),
            searchContainer.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.searchFieldHeight),

            searchButton.trailingAnchor.constraint(equalTo: searchContainer.trailingAnchor, constant: -10),
            searchButton.centerYAnchor.constraint(equalTo: searchContainer.centerYAnchor),
            searchButton.widthAnchor.constraint(equalToConstant: DesignLayout.Metric.buttonIconSize),
            searchButton.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.buttonIconSize),

            searchTextField.leadingAnchor.constraint(equalTo: searchContainer.leadingAnchor, constant: DesignLayout.Metric.md),
            searchTextField.trailingAnchor.constraint(equalTo: searchButton.leadingAnchor, constant: -DesignLayout.Metric.sm),
            searchTextField.topAnchor.constraint(equalTo: searchContainer.topAnchor),
            searchTextField.bottomAnchor.constraint(equalTo: searchContainer.bottomAnchor)
        ])
    }

    private func setupCategories() {
        categoryHeaderView.translatesAutoresizingMaskIntoConstraints = false
        categoryHeaderView.onCategorySelected = { [weak self] category in
            self?.resetSearch()
            self?.selectedCategory = category
            self?.applyFilters()
        }
        view.addSubview(categoryHeaderView)

        NSLayoutConstraint.activate([
            categoryHeaderView.topAnchor.constraint(equalTo: searchContainer.bottomAnchor, constant: DesignLayout.Metric.md),
            categoryHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            categoryHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            categoryHeaderView.heightAnchor.constraint(equalToConstant: DesignLayout.Metric.categoryHeaderHeight)
        ])
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 88
        tableView.keyboardDismissMode = .onDrag
        tableView.separatorStyle = .none
        tableView.register(ProductTableViewCell.self, forCellReuseIdentifier: ProductTableViewCell.reuseIdentifier)
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: categoryHeaderView.bottomAnchor, constant: DesignLayout.Metric.sm),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.$products
            .sink { [weak self] products in
                self?.allProducts = products
                self?.applyFilters()
                self?.refreshControl.endRefreshing()
            }
            .store(in: &cancellables)

        viewModel.$categories
            .sink { [weak self] categories in
                guard let self else { return }
                categoryHeaderView.setCategories(categories)

                if let selectedCategory, categories.contains(selectedCategory) {
                    categoryHeaderView.setSelectedCategory(selectedCategory)
                } else {
                    selectedCategory = categories.first
                    categoryHeaderView.setSelectedCategory(selectedCategory)
                    applyFilters()
                }
            }
            .store(in: &cancellables)
    }

    @objc private func didTapSearch() {
        view.endEditing(true)
        searchText = searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        applyFilters()
    }

    @objc private func didChangeSearchText() {
        searchText = searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        applyFilters()
    }

    @objc private func didPullToRefresh() {
        viewModel.makeAPICall()
    }

    private func applyFilters() {
        var results = allProducts

        if let selectedCategory {
            results = results.filter { $0.category == selectedCategory }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            results = results.filter {
                $0.title.lowercased().contains(query) || $0.description.lowercased().contains(query)
            }
        }

        filteredProducts = results
        tableView.reloadData()
    }

    private func resetSearch() {
        guard !searchText.isEmpty || !(searchTextField.text ?? "").isEmpty else { return }
        searchText = ""
        searchTextField.text = ""
    }
}

extension HomeViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredProducts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ProductTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? ProductTableViewCell else {
            return UITableViewCell()
        }
        let product = filteredProducts[indexPath.row]
        cell.configure(with: product)
        return cell
    }
}

extension HomeViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let product = filteredProducts[indexPath.row]
        let detailViewController = ProductDetailViewController(product: product)
        navigationController?.pushViewController(detailViewController, animated: true)
    }
}

extension HomeViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let textRange = Range(range, in: currentText) else { return true }
        searchText = currentText.replacingCharacters(in: textRange, with: string)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        applyFilters()
        return true
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        searchText = ""
        applyFilters()
        return true
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        didTapSearch()
        return true
    }
}
