import SwiftUI

class EventViewModel: ObservableObject {
    @Published var eventSetup = EventSetup()

    var guestCount: Int {
        get { eventSetup.guestCount }
        set { eventSetup.guestCount = newValue }
    }

    var recommendedTableCount: Int {
        eventSetup.recommendedTableCount
    }
}
