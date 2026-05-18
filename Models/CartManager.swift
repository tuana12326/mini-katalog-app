import Foundation

class CartManager {
    static let shared = CartManager()
    private init() {}

    private(set) var items: [Product] = []

    var itemCount: Int { items.count }

    var totalPrice: Double {
        items.reduce(0) { $0 + $1.price }
    }

    func add(_ product: Product) {
        items.append(product)
        NotificationCenter.default.post(name: .cartUpdated, object: nil)
    }

    func remove(at index: Int) {
        guard index < items.count else { return }
        items.remove(at: index)
        NotificationCenter.default.post(name: .cartUpdated, object: nil)
    }

    func contains(_ product: Product) -> Bool {
        items.contains(where: { $0.id == product.id })
    }
}

extension Notification.Name {
    static let cartUpdated = Notification.Name("cartUpdated")
}
