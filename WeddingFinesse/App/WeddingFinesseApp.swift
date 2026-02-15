import SwiftUI

@main
struct WeddingFinesseApp: App {
    @StateObject private var eventViewModel = EventViewModel()
    @StateObject private var cartViewModel = CartViewModel()
    @StateObject private var productStore = ProductStore()
    @StateObject private var arViewModel = ARViewModel()

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(eventViewModel)
                .environmentObject(cartViewModel)
                .environmentObject(productStore)
                .environmentObject(arViewModel)
        }
    }
}
