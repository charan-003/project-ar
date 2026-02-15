import SwiftUI

struct CartView: View {
    @EnvironmentObject var cartViewModel: CartViewModel
    @EnvironmentObject var eventViewModel: EventViewModel

    var body: some View {
        VStack(spacing: 0) {
            if cartViewModel.items.isEmpty {
                emptyState
            } else {
                cartList
                cartFooter
            }
        }
        .background(Theme.background)
        .navigationTitle("Cart (\(cartViewModel.itemCount) items)")
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "cart")
                .font(.system(size: 60))
                .foregroundColor(Theme.textSecondary.opacity(0.3))
            Text("Your cart is empty")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Theme.textSecondary)
            Text("Browse products and add items to get started")
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary.opacity(0.7))
            Spacer()
        }
    }

    // MARK: - Cart List

    private var cartList: some View {
        List {
            Section {
                ForEach(cartViewModel.items) { item in
                    CartItemRow(item: item) { newQty in
                        withAnimation {
                            cartViewModel.updateQuantity(for: item, quantity: newQty)
                        }
                    }
                }
                .onDelete { indexSet in
                    withAnimation {
                        cartViewModel.items.remove(atOffsets: indexSet)
                    }
                }
            } header: {
                HStack {
                    Text("Selected Items")
                    Spacer()
                    Text("\(cartViewModel.items.count) product\(cartViewModel.items.count == 1 ? "" : "s")")
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Footer

    private var cartFooter: some View {
        VStack(spacing: 16) {
            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Estimated Total")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                    Text("$\(String(format: "%.2f", cartViewModel.totalPrice))")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.primary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(cartViewModel.itemCount) total items")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                    Text("\(eventViewModel.recommendedTableCount) tables")
                        .font(.subheadline)
                        .foregroundColor(Theme.accent)
                }
            }
            .padding(.horizontal, 24)

            HStack(spacing: 16) {
                Button {
                    withAnimation {
                        cartViewModel.clearCart()
                    }
                } label: {
                    Text("Clear All")
                        .font(.headline)
                        .foregroundColor(Theme.destructive)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Theme.destructive.opacity(0.5), lineWidth: 1.5)
                        )
                }

                NavigationLink {
                    ARPreviewView()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arkit")
                        Text("Preview in AR")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Theme.accent)
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Theme.cardBackground)
    }
}

// MARK: - Cart Item Row

struct CartItemRow: View {
    let item: CartItem
    let onQuantityChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 16) {
            // Color indicator
            colorIndicator

            // Product info
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.name)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                Text(item.product.category.displayName)
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                Text("$\(String(format: "%.2f", item.product.price)) /ea")
                    .font(.caption)
                    .foregroundColor(Theme.primary.opacity(0.7))
            }

            Spacer()

            // Quantity stepper
            HStack(spacing: 12) {
                Button {
                    onQuantityChange(item.quantity - 1)
                } label: {
                    Image(systemName: "minus.circle")
                        .font(.title3)
                        .foregroundColor(item.quantity <= 1 ? Theme.destructive : Theme.primary)
                }

                Text("\(item.quantity)")
                    .font(.title3.monospacedDigit())
                    .fontWeight(.semibold)
                    .frame(minWidth: 32)
                    .contentTransition(.numericText())

                Button {
                    onQuantityChange(item.quantity + 1)
                } label: {
                    Image(systemName: "plus.circle")
                        .font(.title3)
                        .foregroundColor(Theme.primary)
                }
            }

            // Subtotal
            Text("$\(String(format: "%.2f", item.subtotal))")
                .font(.headline.monospacedDigit())
                .foregroundColor(Theme.primary)
                .frame(minWidth: 75, alignment: .trailing)
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var colorIndicator: some View {
        if let hex = item.product.color {
            Circle()
                .fill(Color(hex: hex))
                .frame(width: 44, height: 44)
                .overlay(
                    Circle().strokeBorder(Color.black.opacity(0.1), lineWidth: 1)
                )
        } else {
            Circle()
                .fill(Theme.accent.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: item.product.category.iconName)
                        .font(.body)
                        .foregroundColor(Theme.primary)
                )
        }
    }
}
