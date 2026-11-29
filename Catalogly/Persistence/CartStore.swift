import Foundation
import CoreData

extension Notification.Name {
    static let cartDidChange = Notification.Name("cartDidChange")
}

final class CartStore {

    static let shared = CartStore()

    private let container: NSPersistentContainer

    private init() {
        container = NSPersistentContainer(
            name: "CataloglyCart",
            managedObjectModel: Self.managedObjectModel
        )
        container.loadPersistentStores { _, error in
            if let error {
                assertionFailure("Failed to load cart store: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func add(product: Product) {
        let context = container.viewContext
        let entity: CartItemEntity
        if let existing = fetchEntity(productID: product.id, context: context) {
            entity = existing
        } else {
            entity = CartItemEntity(context: context)
            entity.id = Int64(product.id)
        }

        entity.title = product.title
        entity.price = product.price
        entity.productDescription = product.description
        entity.category = product.category
        entity.image = product.image
        entity.ratingRate = product.rating.rate
        entity.ratingCount = Int64(product.rating.count)
        entity.addedAt = Date()

        saveContext()
        NotificationCenter.default.post(name: .cartDidChange, object: nil)
    }

    func remove(productID: Int) {
        let context = container.viewContext
        guard let entity = fetchEntity(productID: productID, context: context) else { return }
        context.delete(entity)
        saveContext()
        NotificationCenter.default.post(name: .cartDidChange, object: nil)
    }

    func contains(productID: Int) -> Bool {
        let context = container.viewContext
        return fetchEntity(productID: productID, context: context) != nil
    }

    // Returns true when item was added, false when it was removed.
    func toggle(product: Product) -> Bool {
        if contains(productID: product.id) {
            remove(productID: product.id)
            return false
        }

        add(product: product)
        return true
    }

    func fetchProducts() -> [Product] {
        let context = container.viewContext
        let request = CartItemEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: #keyPath(CartItemEntity.addedAt), ascending: false)]

        guard let items = try? context.fetch(request) else {
            return []
        }

        return items.map {
            Product(
                id: Int($0.id),
                title: $0.title,
                price: $0.price,
                description: $0.productDescription,
                category: $0.category,
                image: $0.image,
                rating: ProductRating(rate: $0.ratingRate, count: Int($0.ratingCount))
            )
        }
    }

    func cartCount() -> Int {
        let context = container.viewContext
        let request = CartItemEntity.fetchRequest()
        return (try? context.count(for: request)) ?? 0
    }

    func saveContext() {
        let context = container.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save cart context: \(error)")
        }
    }

    private func fetchEntity(productID: Int, context: NSManagedObjectContext) -> CartItemEntity? {
        let request = CartItemEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %d", productID)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private static var managedObjectModel: NSManagedObjectModel = {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = "CartItemEntity"
        entity.managedObjectClassName = NSStringFromClass(CartItemEntity.self)

        let id = NSAttributeDescription()
        id.name = "id"
        id.attributeType = .integer64AttributeType
        id.isOptional = false

        let title = NSAttributeDescription()
        title.name = "title"
        title.attributeType = .stringAttributeType
        title.isOptional = false

        let price = NSAttributeDescription()
        price.name = "price"
        price.attributeType = .doubleAttributeType
        price.isOptional = false

        let productDescription = NSAttributeDescription()
        productDescription.name = "productDescription"
        productDescription.attributeType = .stringAttributeType
        productDescription.isOptional = false

        let category = NSAttributeDescription()
        category.name = "category"
        category.attributeType = .stringAttributeType
        category.isOptional = false

        let image = NSAttributeDescription()
        image.name = "image"
        image.attributeType = .stringAttributeType
        image.isOptional = false

        let ratingRate = NSAttributeDescription()
        ratingRate.name = "ratingRate"
        ratingRate.attributeType = .doubleAttributeType
        ratingRate.isOptional = false

        let ratingCount = NSAttributeDescription()
        ratingCount.name = "ratingCount"
        ratingCount.attributeType = .integer64AttributeType
        ratingCount.isOptional = false

        let addedAt = NSAttributeDescription()
        addedAt.name = "addedAt"
        addedAt.attributeType = .dateAttributeType
        addedAt.isOptional = false

        entity.properties = [id, title, price, productDescription, category, image, ratingRate, ratingCount, addedAt]
        model.entities = [entity]
        return model
    }()
}
