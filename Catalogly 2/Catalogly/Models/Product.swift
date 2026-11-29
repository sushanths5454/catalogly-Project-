import Foundation

struct ProductRating: Decodable {
    let rate: Double
    let count: Int
}

struct Product: Decodable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let image: String
    let rating: ProductRating

    static func uniqueCategories(from products: [Product]) -> [String] {
        Array(Set(products.map { $0.category })).sorted()
    }
}
