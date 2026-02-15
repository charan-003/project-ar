import Foundation

enum ProductCategory: String, Codable, CaseIterable, Identifiable {
    case tablecloths
    case chairCovers
    case centerpieces
    case backdrops
    case runners
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tablecloths: return "Tablecloths & Overlays"
        case .chairCovers: return "Chair Covers & Sashes"
        case .centerpieces: return "Centerpieces & Vases"
        case .backdrops: return "Backdrops & Arches"
        case .runners: return "Runners & Napkins"
        case .other: return "Other Decorations"
        }
    }

    var iconName: String {
        switch self {
        case .tablecloths: return "tablecells"
        case .chairCovers: return "chair.lounge"
        case .centerpieces: return "leaf"
        case .backdrops: return "rectangle.portrait.arrowtriangle.2.outward"
        case .runners: return "rectangle.split.3x1"
        case .other: return "sparkles"
        }
    }
}
