import Foundation
import Combine

final class HomeTabViewModel {

    @Published private(set) var products: [Product] = []
    @Published private(set) var categories: [String] = []
    @Published private(set) var errorMessage: String?

    private let networkManager: NetworkManager
    private var cancellables = Set<AnyCancellable>()

    init(networkManager: NetworkManager = .shared) {
        self.networkManager = networkManager
    }

    func makeAPICall() {
        networkManager
            .request("https://fakestoreapi.com/products", responseType: [Product].self)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] responseItems in
                self?.errorMessage = nil
                self?.products = responseItems
                self?.categories = Product.uniqueCategories(from: responseItems)
            }
            .store(in: &cancellables)
    }

    func products(in category: String) -> [Product] {
        products.filter { $0.category == category }
    }
}
