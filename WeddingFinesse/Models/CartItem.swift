import Foundation

struct CartItem: Identifiable {
    let id: UUID
    let product: Product
    var quantity: Int
    var placedCount: Int = 0

    init(product: Product, quantity: Int) {
        self.id = UUID()
        self.product = product
        self.quantity = quantity
        self.placedCount = 0
    }

    var subtotal: Double {
        Double(quantity) * product.price
    }

    var isFullyPlaced: Bool {
        placedCount >= quantity
    }

    var remainingToPlace: Int {
        max(0, quantity - placedCount)
    }
}

extension CartItem: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: CartItem, rhs: CartItem) -> Bool {
        lhs.id == rhs.id
    }
}
