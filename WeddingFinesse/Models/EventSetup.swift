import Foundation

struct EventSetup {
    var guestCount: Int = 50
    static let guestsPerTable: Int = 8
    static let minGuests: Int = 10
    static let maxGuests: Int = 500

    var recommendedTableCount: Int {
        Int(ceil(Double(guestCount) / Double(Self.guestsPerTable)))
    }
}
