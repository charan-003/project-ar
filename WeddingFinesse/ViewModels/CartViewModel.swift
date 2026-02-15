import SwiftUI

class CartViewModel: ObservableObject {
    @Published var items: [CartItem] = []

    var totalPrice: Double {
        items.reduce(0) { $0 + $1.subtotal }
    }

    var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    func addProduct(_ product: Product, quantity: Int) {
        if let index = items.firstIndex(where: { $0.product.id == product.id }) {
            items[index].quantity = quantity
        } else {
            items.append(CartItem(product: product, quantity: quantity))
        }
    }

    func removeProduct(_ product: Product) {
        items.removeAll { $0.product.id == product.id }
    }

    func updateQuantity(for item: CartItem, quantity: Int) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            if quantity <= 0 {
                items.remove(at: index)
            } else {
                items[index].quantity = quantity
            }
        }
    }

    func clearCart() {
        items.removeAll()
    }

    func contains(_ product: Product) -> Bool {
        items.contains { $0.product.id == product.id }
    }

    func quantity(for product: Product) -> Int {
        items.first(where: { $0.product.id == product.id })?.quantity ?? 0
    }
}
