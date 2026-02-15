import SwiftUI

// AR state is now managed by ARSessionManager and PlacementManager directly.
// This ViewModel is retained for the environment object injection in WeddingFinesseApp.

class ARViewModel: ObservableObject {
    @Published var isARSessionActive: Bool = false
}
