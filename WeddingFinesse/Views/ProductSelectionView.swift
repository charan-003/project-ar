import SwiftUI

struct ProductSelectionView: View {
    @EnvironmentObject var productStore: ProductStore
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var eventViewModel: EventViewModel

    @State private var selectedCategory: ProductCategory = .tablecloths
    @State private var addedProductId: String?

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Category Tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(ProductCategory.allCases) { category in
                        CategoryTab(
                            category: category,
                            isSelected: selectedCategory == category
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedCategory = category
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .background(
                Theme.cardBackground
                    .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
            )

            // MARK: - Product Grid
            let products = productStore.products(for: selectedCategory)

            if products.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundColor(Theme.textSecondary.opacity(0.4))
                    Text("No products in this category yet")
                        .foregroundColor(Theme.textSecondary)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(
                        columns: [
                            GridItem(.adaptive(minimum: 220, maximum: 300), spacing: 16)
                        ],
                        spacing: 16
                    ) {
                        ForEach(products) { product in
                            ProductCard(
                                product: product,
                                isInCart: cartViewModel.contains(product),
                                cartQuantity: cartViewModel.quantity(for: product),
                                showAddedFeedback: addedProductId == product.id
                            ) {
                                addToCart(product)
                            }
                        }
                    }
                    .padding(20)
                }
            }
        }
        .background(Theme.background)
        .navigationTitle("Products")
    }

    private func addToCart(_ product: Product) {
        let quantity: Int
        if product.isTablecloth {
            quantity = eventViewModel.recommendedTableCount
        } else if product.isBackdrop {
            quantity = 1
        } else if product.isChairCover {
            quantity = eventViewModel.recommendedTableCount * EventSetup.guestsPerTable
        } else {
            quantity = eventViewModel.recommendedTableCount
        }
        cartViewModel.addProduct(product, quantity: quantity)

        withAnimation(.spring(response: 0.3)) {
            addedProductId = product.id
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                if addedProductId == product.id {
                    addedProductId = nil
                }
            }
        }
    }
}

// MARK: - Category Tab

struct CategoryTab: View {
    let category: ProductCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: category.iconName)
                    .font(.subheadline)
                Text(category.displayName)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? Theme.primary : Color.clear)
            )
            .foregroundColor(isSelected ? .white : Theme.textPrimary)
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.clear : Theme.primary.opacity(0.3),
                        lineWidth: 1
                    )
            )
        }
    }
}

// MARK: - Product Card

struct ProductCard: View {
    let product: Product
    let isInCart: Bool
    let cartQuantity: Int
    let showAddedFeedback: Bool
    let onAdd: () -> Void

    private var productColor: Color {
        if let hex = product.color {
            return Color(hex: hex)
        }
        return Theme.accent
    }

    private var bgGradient: LinearGradient {
        if let hex = product.color {
            let base = Color(hex: hex)
            return LinearGradient(
                colors: [base.opacity(0.15), base.opacity(0.35)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        return LinearGradient(
            colors: [Theme.accent.opacity(0.1), Theme.primary.opacity(0.18)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            // Visual preview area
            ZStack {
                bgGradient

                // Product visual
                productVisual

                // Cart badge
                if isInCart {
                    VStack {
                        HStack {
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "cart.fill")
                                    .font(.caption2)
                                Text("\(cartQuantity)")
                                    .font(.caption.bold().monospacedDigit())
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Theme.accent))
                            .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
                        }
                        Spacer()
                    }
                    .padding(10)
                }
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            // Info area
            VStack(spacing: 8) {
                // Color dot + name
                HStack(spacing: 8) {
                    if product.color != nil {
                        Circle()
                            .fill(productColor)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().strokeBorder(.white, lineWidth: 1.5))
                            .shadow(color: productColor.opacity(0.4), radius: 2)
                    }
                    Text(product.name)
                        .font(.subheadline.bold())
                        .foregroundColor(Theme.textPrimary)
                        .lineLimit(1)
                    Spacer()
                }

                Text(product.description)
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, minHeight: 28, alignment: .topLeading)

                HStack {
                    Text("$\(String(format: "%.2f", product.price))")
                        .font(.title3.bold())
                        .foregroundColor(Theme.primary)
                    Text("/ea")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)

                    Spacer()

                    Button(action: onAdd) {
                        HStack(spacing: 5) {
                            Image(systemName: showAddedFeedback ? "checkmark.circle.fill" : (isInCart ? "arrow.triangle.2.circlepath" : "plus.circle.fill"))
                                .font(.body)
                            Text(showAddedFeedback ? "Added!" : (isInCart ? "Update" : "Add"))
                                .font(.caption.bold())
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(showAddedFeedback ? Color.green : Theme.accent)
                        )
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.cardBackground)
                .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(isInCart ? Theme.accent.opacity(0.3) : .clear, lineWidth: 2)
        )
    }

    @ViewBuilder
    private var productVisual: some View {
        switch product.category {
        case .tablecloths:
            tableclothVisual
        case .chairCovers:
            chairCoverVisual
        case .centerpieces:
            centerpieceVisual
        case .backdrops:
            backdropVisual
        case .runners:
            runnerVisual
        case .other:
            otherVisual
        }
    }

    // Tablecloth: round table with draped cloth
    private var tableclothVisual: some View {
        ZStack {
            // Table silhouette
            Ellipse()
                .fill(productColor.opacity(0.7))
                .frame(width: 100, height: 40)
                .offset(y: 10)
                .shadow(color: productColor.opacity(0.3), radius: 8, y: 4)

            // Cloth drape
            RoundedRectangle(cornerRadius: 6)
                .fill(productColor)
                .frame(width: 90, height: 55)
                .offset(y: 20)

            // Table top
            Ellipse()
                .fill(productColor)
                .frame(width: 100, height: 40)
                .overlay(
                    Ellipse()
                        .fill(.white.opacity(0.25))
                        .frame(width: 60, height: 22)
                        .offset(x: -8, y: -4)
                )
                .shadow(color: .black.opacity(0.15), radius: 4, y: 2)

            // Icon overlay
            Image(systemName: "tablecells")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))
                .offset(y: -2)
        }
    }

    // Chair cover: chair shape with color overlay
    private var chairCoverVisual: some View {
        ZStack {
            // Chair back
            RoundedRectangle(cornerRadius: 8)
                .fill(productColor.opacity(0.85))
                .frame(width: 50, height: 60)
                .offset(y: -15)
                .shadow(color: productColor.opacity(0.3), radius: 6, y: 3)

            // Chair seat
            RoundedRectangle(cornerRadius: 4)
                .fill(productColor.opacity(0.65))
                .frame(width: 60, height: 20)
                .offset(y: 25)

            // Sash / bow
            if product.name.lowercased().contains("sash") {
                Image(systemName: "wind")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .offset(y: 5)
            } else {
                Image(systemName: "chair.lounge.fill")
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }

    // Centerpiece: decorative icon with glow
    private var centerpieceVisual: some View {
        ZStack {
            // Glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [productColor.opacity(0.5), .clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 60
                    )
                )
                .frame(width: 120, height: 120)

            // Base plate
            Ellipse()
                .fill(.white.opacity(0.2))
                .frame(width: 70, height: 20)
                .offset(y: 30)

            Image(systemName: product.sfSymbol)
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [productColor, productColor.opacity(0.6)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: productColor.opacity(0.5), radius: 8)
        }
    }

    // Backdrop: stage-like rectangle
    private var backdropVisual: some View {
        ZStack {
            // Stage floor
            Rectangle()
                .fill(.black.opacity(0.08))
                .frame(height: 30)
                .offset(y: 60)

            // Backdrop panel
            RoundedRectangle(cornerRadius: 4)
                .fill(productColor.opacity(0.8))
                .frame(width: 120, height: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.white.opacity(0.1))
                        .frame(width: 100, height: 80)
                )
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)

            Image(systemName: product.sfSymbol)
                .font(.system(size: 30, weight: .light))
                .foregroundColor(.white.opacity(0.7))
        }
    }

    // Runner: elongated strip with pattern
    private var runnerVisual: some View {
        ZStack {
            // Table surface
            RoundedRectangle(cornerRadius: 6)
                .fill(.white.opacity(0.3))
                .frame(width: 140, height: 50)

            // Runner strip
            RoundedRectangle(cornerRadius: 3)
                .fill(productColor)
                .frame(width: 140, height: 22)
                .overlay(
                    HStack(spacing: 12) {
                        ForEach(0..<5, id: \.self) { _ in
                            Circle()
                                .fill(.white.opacity(0.2))
                                .frame(width: 6, height: 6)
                        }
                    }
                )
                .shadow(color: productColor.opacity(0.3), radius: 4, y: 2)

            if product.name.lowercased().contains("napkin") {
                Image(systemName: "square.stack.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white.opacity(0.7))
                    .offset(y: -25)
            }
        }
    }

    // Other: sparkle/party items
    private var otherVisual: some View {
        ZStack {
            // Decorative circles
            Circle()
                .fill(Theme.accent.opacity(0.15))
                .frame(width: 80, height: 80)
                .offset(x: -20, y: -10)

            Circle()
                .fill(Theme.primary.opacity(0.1))
                .frame(width: 60, height: 60)
                .offset(x: 30, y: 15)

            Image(systemName: product.sfSymbol)
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Theme.accent, Theme.primary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Theme.accent.opacity(0.4), radius: 6)
        }
    }
}
