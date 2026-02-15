import SwiftUI
import ARKit

struct ARPreviewView: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    @StateObject private var sessionManager = ARSessionManager()
    @StateObject private var placementManager = PlacementManager()

    @State private var selectedItemId: UUID? = nil
    @State private var isDeleteMode: Bool = false
    @State private var statusMessage: String = "Select an item below, then tap to place"
    @State private var showingClearConfirm: Bool = false
    @State private var arCartItems: [CartItem] = []
    @Environment(\.dismiss) private var dismiss

    private var selectedProduct: Product? {
        arCartItems.first(where: { $0.id == selectedItemId })?.product
    }

    var body: some View {
        ZStack {
            // AR Camera — full screen
            ARContainerView(
                sessionManager: sessionManager,
                placementManager: placementManager,
                selectedProduct: selectedProduct,
                isDeleteMode: isDeleteMode,
                onPlaced: { product in
                    incrementPlacedCount(for: product)
                },
                onDeleted: { productId in
                    decrementPlacedCount(for: productId)
                },
                onStatus: { msg in
                    showStatus(msg)
                }
            )
            .ignoresSafeArea()

            // Overlay UI
            VStack(spacing: 0) {
                topBar
                Spacer()
                if !statusMessage.isEmpty {
                    statusBanner
                }
                cartSelectorPanel
                bottomActions
            }
        }
        .navigationTitle("")
        .navigationBarHidden(true)
        .alert("Clear All Items?", isPresented: $showingClearConfirm) {
            Button("Clear", role: .destructive) {
                let counts = placementManager.clearAll()
                for i in arCartItems.indices {
                    arCartItems[i].placedCount = 0
                }
                showStatus("All items cleared")
            }
            Button("Cancel", role: .cancel) {}
        }
        .onAppear {
            arCartItems = cartViewModel.items
        }
        .onDisappear {
            sessionManager.pause()
        }
    }

    // MARK: - Helpers

    private func incrementPlacedCount(for product: Product) {
        if let idx = arCartItems.firstIndex(where: { $0.product.id == product.id }) {
            if arCartItems[idx].placedCount < arCartItems[idx].quantity {
                arCartItems[idx].placedCount += 1
                let remaining = arCartItems[idx].remainingToPlace
                if remaining > 0 {
                    showStatus("\(product.name) placed! \(remaining) remaining")
                } else {
                    showStatus("\(product.name) — all \(arCartItems[idx].quantity) placed ✓")
                }
            }
        }
    }

    private func decrementPlacedCount(for productId: String) {
        if let idx = arCartItems.firstIndex(where: { $0.product.id == productId }) {
            arCartItems[idx].placedCount = max(0, arCartItems[idx].placedCount - 1)
        }
    }

    private func showStatus(_ msg: String) {
        withAnimation(.easeInOut(duration: 0.15)) {
            statusMessage = msg
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation {
                if statusMessage == msg { statusMessage = "" }
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(.black.opacity(0.55)))
            }

            Spacer()

            HStack(spacing: 6) {
                Circle()
                    .fill(sessionManager.floorDetected ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                Text(sessionManager.statusMessage)
                    .font(.caption)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(.black.opacity(0.55)))

            Spacer()

            if isDeleteMode {
                Text("DELETE MODE")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.red.opacity(0.8)))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }

    // MARK: - Status Banner

    private var statusBanner: some View {
        Text(statusMessage)
            .font(.subheadline.bold())
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Capsule().fill(.black.opacity(0.7)))
            .padding(.bottom, 6)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Cart Selector Panel

    private var cartSelectorPanel: some View {
        VStack(spacing: 6) {
            HStack {
                Text("YOUR ITEMS")
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text("Tap to select, then tap on floor/wall")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(arCartItems) { item in
                        cartItemCard(item: item)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .padding(.horizontal, 8)
    }

    private func cartItemCard(item: CartItem) -> some View {
        let isSelected = selectedItemId == item.id && !isDeleteMode
        let isComplete = item.isFullyPlaced

        return Button {
            if isDeleteMode { isDeleteMode = false }
            withAnimation(.easeInOut(duration: 0.15)) {
                selectedItemId = item.id
            }
            showStatus("Tap on floor/wall to place \(item.product.name)")
        } label: {
            VStack(spacing: 6) {
                // Product icon
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(item.product.displayColor.opacity(0.3))
                        .frame(width: 50, height: 50)

                    Image(systemName: item.product.sfSymbol)
                        .font(.system(size: 22))
                        .foregroundColor(item.product.displayColor)

                    if isComplete {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.green)
                            .offset(x: 18, y: -18)
                    }
                }

                // Name
                Text(item.product.name)
                    .font(.caption2.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .frame(width: 70)

                // Counter
                Text("\(item.placedCount)/\(item.quantity)")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundColor(isComplete ? .green : .white.opacity(0.8))

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(.white.opacity(0.2))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(isComplete ? Color.green : Theme.accent)
                            .frame(width: item.quantity > 0 ? geo.size.width * CGFloat(item.placedCount) / CGFloat(item.quantity) : 0)
                    }
                }
                .frame(width: 60, height: 4)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 6)
            .frame(width: 82)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Theme.accent.opacity(0.3) : .white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: 2)
            )
        }
    }

    // MARK: - Bottom Actions

    private var bottomActions: some View {
        HStack(spacing: 12) {
            // Delete mode toggle
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isDeleteMode.toggle()
                    if isDeleteMode {
                        selectedItemId = nil
                        showStatus("Tap any placed object to delete it")
                    } else {
                        showStatus("Delete mode off")
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: isDeleteMode ? "xmark.circle.fill" : "trash")
                    Text(isDeleteMode ? "Cancel Delete" : "Delete Mode")
                }
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(isDeleteMode ? Color.red : Color.red.opacity(0.6))
                )
            }

            Spacer()

            // Clear all
            Button {
                showingClearConfirm = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Clear All")
                }
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Capsule().fill(.white.opacity(0.2)))
            }

            // Done
            Button {
                dismiss()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "checkmark")
                    Text("Done")
                }
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Capsule().fill(Theme.accent))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .padding(.top, 6)
    }
}
