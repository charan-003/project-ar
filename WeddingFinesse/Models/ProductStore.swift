import Foundation

class ProductStore: ObservableObject {
    @Published var products: [Product] = []

    init() {
        loadProducts()
    }

    func products(for category: ProductCategory) -> [Product] {
        products.filter { $0.category == category }
    }

    private func loadProducts() {
        if let url = Bundle.main.url(forResource: "ProductData", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let catalog = try? JSONDecoder().decode(ProductCatalog.self, from: data) {
            self.products = catalog.allProducts
        } else {
            loadDefaultProducts()
        }
    }

    private func loadDefaultProducts() {
        let tablecloths: [Product] = [
            Product(id: "tc1", name: "Burgundy Satin", category: .tablecloths, color: "#722F37", price: 15, description: "Rich burgundy satin tablecloth"),
            Product(id: "tc2", name: "Navy Blue Satin", category: .tablecloths, color: "#1B365D", price: 15, description: "Elegant navy blue satin"),
            Product(id: "tc3", name: "Gold Satin", category: .tablecloths, color: "#CFB53B", price: 18, description: "Luxurious gold satin"),
            Product(id: "tc4", name: "Ivory Polyester", category: .tablecloths, color: "#FFFFF0", price: 12, description: "Classic ivory polyester"),
            Product(id: "tc5", name: "Blush Pink Satin", category: .tablecloths, color: "#DE98A0", price: 15, description: "Romantic blush pink satin"),
            Product(id: "tc6", name: "Hunter Green Satin", category: .tablecloths, color: "#355E3B", price: 15, description: "Deep hunter green satin"),
        ]

        let chairCovers: [Product] = [
            Product(id: "cc1", name: "White Spandex Cover", category: .chairCovers, color: "#FFFFFF", price: 5, description: "Stretch white chair cover"),
            Product(id: "cc2", name: "Ivory Chair Cover", category: .chairCovers, color: "#FFFFF0", price: 5, description: "Elegant ivory chair cover"),
            Product(id: "cc3", name: "Gold Organza Sash", category: .chairCovers, color: "#CFB53B", price: 3, description: "Gold organza chair sash"),
            Product(id: "cc4", name: "Burgundy Satin Sash", category: .chairCovers, color: "#722F37", price: 3, description: "Burgundy satin chair sash"),
        ]

        let centerpieces: [Product] = [
            Product(id: "cp1", name: "Gold Candelabra", category: .centerpieces, color: "#CFB53B", price: 35, description: "Tall gold candelabra centerpiece"),
            Product(id: "cp2", name: "Crystal Vase Arrangement", category: .centerpieces, color: nil, price: 45, description: "Crystal vase with floral arrangement"),
            Product(id: "cp3", name: "Floating Candle Bowl", category: .centerpieces, color: nil, price: 25, description: "Glass bowl with floating candles"),
        ]

        let backdrops: [Product] = [
            Product(id: "bd1", name: "Floral Arch", category: .backdrops, color: nil, price: 250, description: "Beautiful floral wedding arch"),
            Product(id: "bd2", name: "White Drape Backdrop", category: .backdrops, color: "#FFFFFF", price: 150, description: "Elegant white drape backdrop"),
            Product(id: "bd3", name: "Gold Sequin Backdrop", category: .backdrops, color: "#CFB53B", price: 200, description: "Shimmering gold sequin wall"),
        ]

        let runners: [Product] = [
            Product(id: "rn1", name: "Gold Table Runner", category: .runners, color: "#CFB53B", price: 8, description: "Satin gold table runner"),
            Product(id: "rn2", name: "Lace Table Runner", category: .runners, color: "#FFFFF0", price: 10, description: "Vintage lace runner"),
            Product(id: "rn3", name: "Burgundy Napkin Set (8)", category: .runners, color: "#722F37", price: 2, description: "Set of 8 satin napkins"),
            Product(id: "rn4", name: "Navy Napkin Set (8)", category: .runners, color: "#1B365D", price: 2, description: "Set of 8 satin napkins"),
        ]

        let other: [Product] = [
            Product(id: "ot1", name: "String Light Curtain", category: .other, color: nil, price: 75, description: "Fairy light curtain backdrop"),
            Product(id: "ot2", name: "Balloon Garland", category: .other, color: nil, price: 120, description: "Custom color balloon garland"),
            Product(id: "ot3", name: "Aisle Petal Basket", category: .other, color: nil, price: 30, description: "Rose petal basket for aisle"),
        ]

        products = tablecloths + chairCovers + centerpieces + backdrops + runners + other
    }
}

// MARK: - JSON Decoding Support

struct ProductCatalog: Codable {
    let tablecloths: [Product]?
    let chairCovers: [Product]?
    let centerpieces: [Product]?
    let backdrops: [Product]?
    let runners: [Product]?
    let other: [Product]?

    var allProducts: [Product] {
        var result: [Product] = []
        result.append(contentsOf: tablecloths ?? [])
        result.append(contentsOf: chairCovers ?? [])
        result.append(contentsOf: centerpieces ?? [])
        result.append(contentsOf: backdrops ?? [])
        result.append(contentsOf: runners ?? [])
        result.append(contentsOf: other ?? [])
        return result
    }
}
