import SwiftUI

struct EventSetupView: View {
    @EnvironmentObject var eventViewModel: EventViewModel
    @State private var guestText: String = ""
    @FocusState private var guestFieldFocused: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // MARK: - Header
                VStack(spacing: 8) {
                    Image(systemName: "person.2.circle")
                        .font(.system(size: 60))
                        .foregroundColor(Theme.accent)
                    Text("Event Setup")
                        .font(.system(.largeTitle, design: .serif))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)
                    Text("Tell us about your event")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                }
                .padding(.top, 40)

                // MARK: - Guest Count Card
                VStack(spacing: 20) {
                    Text("Number of Guests")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)

                    HStack(spacing: 20) {
                        Button {
                            adjustGuests(by: -10)
                        } label: {
                            Text("-10")
                                .font(.subheadline.bold())
                                .foregroundColor(Theme.primary)
                                .frame(width: 50, height: 44)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.primary.opacity(0.1)))
                        }
                        .buttonRepeatBehavior(.enabled)

                        Button {
                            adjustGuests(by: -1)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 36))
                                .foregroundColor(Theme.primary)
                        }
                        .buttonRepeatBehavior(.enabled)

                        TextField("", text: $guestText)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.textPrimary)
                            .multilineTextAlignment(.center)
                            .keyboardType(.numberPad)
                            .focused($guestFieldFocused)
                            .frame(width: 140, height: 70)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Theme.background)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .strokeBorder(guestFieldFocused ? Theme.accent : Theme.primary.opacity(0.2), lineWidth: 2)
                                    )
                            )
                            .onChange(of: guestText) { _, newValue in
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered != newValue { guestText = filtered }
                                if let val = Int(filtered) {
                                    let clamped = min(max(val, EventSetup.minGuests), EventSetup.maxGuests)
                                    eventViewModel.guestCount = clamped
                                }
                            }

                        Button {
                            adjustGuests(by: 1)
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 36))
                                .foregroundColor(Theme.primary)
                        }
                        .buttonRepeatBehavior(.enabled)

                        Button {
                            adjustGuests(by: 10)
                        } label: {
                            Text("+10")
                                .font(.subheadline.bold())
                                .foregroundColor(Theme.primary)
                                .frame(width: 50, height: 44)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.primary.opacity(0.1)))
                        }
                        .buttonRepeatBehavior(.enabled)
                    }

                    Text("Range: \(EventSetup.minGuests) – \(EventSetup.maxGuests) guests")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Theme.cardBackground)
                        .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
                )
                .padding(.horizontal, 40)

                // MARK: - Table Recommendation
                VStack(spacing: 16) {
                    Image(systemName: "circle.grid.3x3")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.accent)

                    Text("\(eventViewModel.guestCount) guests")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.textPrimary)

                    HStack(spacing: 6) {
                        Image(systemName: "arrow.right")
                            .font(.headline)
                        Text("\(eventViewModel.recommendedTableCount) tables recommended")
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                    .foregroundColor(Theme.accent)

                    Text("\(EventSetup.guestsPerTable) guests per table")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                }
                .padding(32)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Theme.accent.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(Theme.accent.opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 40)

                // MARK: - Quick Presets
                VStack(spacing: 12) {
                    Text("Quick Presets")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)

                    HStack(spacing: 12) {
                        PresetButton(label: "Intimate", guests: 30) {
                            setGuests(30)
                        }
                        PresetButton(label: "Small", guests: 75) {
                            setGuests(75)
                        }
                        PresetButton(label: "Medium", guests: 150) {
                            setGuests(150)
                        }
                        PresetButton(label: "Large", guests: 250) {
                            setGuests(250)
                        }
                        PresetButton(label: "Grand", guests: 400) {
                            setGuests(400)
                        }
                    }
                }
                .padding(.horizontal, 40)

                Spacer(minLength: 40)
            }
        }
        .background(Theme.background)
        .navigationTitle("Event Setup")
        .onAppear {
            guestText = "\(eventViewModel.guestCount)"
        }
        .onTapGesture {
            guestFieldFocused = false
        }
    }

    private func adjustGuests(by amount: Int) {
        withAnimation(.spring(response: 0.3)) {
            let newVal = min(max(eventViewModel.guestCount + amount, EventSetup.minGuests), EventSetup.maxGuests)
            eventViewModel.guestCount = newVal
            guestText = "\(newVal)"
        }
    }

    private func setGuests(_ count: Int) {
        withAnimation {
            eventViewModel.guestCount = count
            guestText = "\(count)"
        }
    }
}

// MARK: - Preset Button

struct PresetButton: View {
    let label: String
    let guests: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(label)
                    .font(.caption)
                    .fontWeight(.semibold)
                Text("\(guests)")
                    .font(.title3)
                    .fontWeight(.bold)
            }
            .foregroundColor(Theme.primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.cardBackground)
                    .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Theme.primary.opacity(0.2), lineWidth: 1)
            )
        }
    }
}
