import SwiftUI

struct MainView: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    @State private var selectedTab: AppTab? = .eventSetup

    enum AppTab: String, CaseIterable, Identifiable {
        case eventSetup = "Event Setup"
        case products = "Products"
        case cart = "Cart"
        case arPreview = "AR Preview"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .eventSetup: return "person.2"
            case .products: return "square.grid.2x2"
            case .cart: return "cart"
            case .arPreview: return "arkit"
            }
        }
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedTab) {
                ForEach(AppTab.allCases) { tab in
                    Label {
                        HStack {
                            Text(tab.rawValue)
                            Spacer()
                            if tab == .cart && cartViewModel.itemCount > 0 {
                                Text("\(cartViewModel.itemCount)")
                                    .font(.caption2.bold())
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(Theme.accent))
                            }
                        }
                    } icon: {
                        Image(systemName: tab.icon)
                            .foregroundColor(Theme.accent)
                    }
                    .tag(tab)
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("Wedding Finesse")
            .safeAreaInset(edge: .bottom) {
                brandFooter
            }
        } detail: {
            NavigationStack {
                switch selectedTab ?? .eventSetup {
                case .eventSetup:
                    EventSetupView()
                case .products:
                    ProductSelectionView()
                case .cart:
                    CartView()
                case .arPreview:
                    ARPreviewView()
                }
            }
        }
        .tint(Theme.primary)
    }

    private var brandFooter: some View {
        VStack(spacing: 4) {
            Divider()
            Text("Wedding Finesse")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Theme.accent)
            Text("Venue Preview Tool")
                .font(.caption2)
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }
}
