import UIKit

final class CategoryHeaderView: UIView {

    var onCategorySelected: ((String) -> Void)?

    private var categories: [String] = []
    private var selectedCategory: String?

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = DesignLayout.Metric.sm
        layout.minimumLineSpacing = DesignLayout.Metric.sm
        layout.sectionInset = UIEdgeInsets(top: 6, left: DesignLayout.Metric.md, bottom: 6, right: DesignLayout.Metric.md)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(CategoryCollectionViewCell.self, forCellWithReuseIdentifier: CategoryCollectionViewCell.reuseIdentifier)
        return collectionView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setCategories(_ categories: [String]) {
        self.categories = categories
        collectionView.reloadData()
    }

    func setSelectedCategory(_ category: String?) {
        selectedCategory = category
        collectionView.reloadData()
    }

    private func setupUI() {
        addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func displayName(for category: String) -> String {
        switch category.lowercased() {
        case "men's clothing":
            return "Men"
        case "women's clothing":
            return "Women"
        default:
            return category.capitalized
        }
    }
}

extension CategoryHeaderView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        categories.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: CategoryCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? CategoryCollectionViewCell else {
            return UICollectionViewCell()
        }

        let category = categories[indexPath.item]
        cell.configure(
            title: displayName(for: category),
            isSelected: category == selectedCategory
        )
        return cell
    }
}

extension CategoryHeaderView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: 90, height: 92)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let category = categories[indexPath.item]
        selectedCategory = category
        collectionView.reloadData()
        onCategorySelected?(category)
    }
}
