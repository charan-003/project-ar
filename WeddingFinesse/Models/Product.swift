import SwiftUI

struct Product: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let category: ProductCategory
    let color: String?
    let price: Double
    let description: String

    var displayColor: Color {
        guard let hex = color else { return .gray }
        return Color(hex: hex)
    }

    var isTablecloth: Bool {
        category == .tablecloths
    }

    var isBackdrop: Bool {
        category == .backdrops
    }

    var isChairCover: Bool {
        category == .chairCovers
    }

    var sfSymbol: String {
        switch category {
        case .tablecloths:
            return "circle.fill"
        case .chairCovers:
            if name.lowercased().contains("sash") {
                return "wind"
            }
            return "chair.lounge.fill"
        case .centerpieces:
            if name.lowercased().contains("candelabra") {
                return "flame.fill"
            } else if name.lowercased().contains("vase") || name.lowercased().contains("floral") {
                return "leaf.fill"
            }
            return "drop.fill"
        case .backdrops:
            if name.lowercased().contains("arch") {
                return "archway"
            } else if name.lowercased().contains("sequin") {
                return "sparkles"
            }
            return "rectangle.portrait.fill"
        case .runners:
            if name.lowercased().contains("napkin") {
                return "square.stack.fill"
            }
            return "rectangle.fill"
        case .other:
            if name.lowercased().contains("light") {
                return "light.strip.2"
            } else if name.lowercased().contains("balloon") {
                return "balloon.2.fill"
            } else if name.lowercased().contains("petal") || name.lowercased().contains("basket") {
                return "basket.fill"
            }
            return "sparkle"
        }
    }
}
