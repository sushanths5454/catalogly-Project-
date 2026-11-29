import Foundation
import CoreData

@objc(CartItemEntity)
final class CartItemEntity: NSManagedObject {
    @NSManaged var id: Int64
    @NSManaged var title: String
    @NSManaged var price: Double
    @NSManaged var productDescription: String
    @NSManaged var category: String
    @NSManaged var image: String
    @NSManaged var ratingRate: Double
    @NSManaged var ratingCount: Int64
    @NSManaged var addedAt: Date
}

extension CartItemEntity {
    @nonobjc class func fetchRequest() -> NSFetchRequest<CartItemEntity> {
        NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
    }
}
