import SwiftUI

struct ReviewConfirmView: View {
    @Environment(AppState.self) private var appState
    @State private var vm: BookingViewModel

    init(session: MatchChatSession) {
        _vm = State(initialValue: BookingViewModel(session: session))
    }

    var body: some View {
        Group {
            if let confirmed = vm.confirmed {
                BookingConfirmedView(booking: confirmed)
            } else {
                form
            }
        }
        .t42Screen()
        .navigationTitle("Review & Confirm")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                dateSummaryCard
                addOnsSection
                totalCard
            }
            .padding(20)
        }
        .safeAreaInset(edge: .bottom) { confirmButton }
    }

    private var dateSummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: vm.booking.experience.category.icon)
                    .font(.title2)
                    .foregroundStyle(T42.goldGradient)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(vm.booking.experience.venueName) — \(vm.booking.experience.venueDetail)")
                        .font(.headline)
                        .foregroundStyle(T42.textPrimary)
                    Text(vm.booking.experience.title)
                        .font(.subheadline)
                        .foregroundStyle(T42.textSecondary)
                }
            }

            Divider().overlay(T42.stroke)

            detailRow(icon: "calendar",
                      label: vm.booking.scheduledFor.formatted(date: .complete, time: .omitted))
            detailRow(icon: "clock",
                      label: vm.booking.scheduledFor.formatted(date: .omitted, time: .shortened))
            detailRow(icon: "mappin.and.ellipse",
                      label: vm.booking.experience.address)
            detailRow(icon: "person.2.fill",
                      label: "You & \(vm.booking.companion.firstName)")

            HStack {
                TierBadge(tier: vm.booking.experience.packageTier)
                Spacer()
                PartnerBadge(provider: vm.booking.experience.provider)
            }
        }
        .t42Card(padding: 18)
    }

    private func detailRow(icon: String, label: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(T42.purple)
                .frame(width: 22)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(T42.textPrimary)
        }
    }

    private var addOnsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Make it unforgettable")
            Text("Optional touches, handled before either of you arrives.")
                .font(.caption)
                .foregroundStyle(T42.textSecondary)

            ForEach(vm.availableAddOns) { addOn in
                AddOnRow(addOn: addOn, isSelected: vm.isSelected(addOn)) {
                    withAnimation(.snappy) { vm.toggle(addOn) }
                }
            }
        }
    }

    private var totalCard: some View {
        VStack(spacing: 10) {
            priceRow("Experience for two", vm.booking.experience.estimatedCost)
            if vm.booking.addOnTotal > 0 {
                priceRow("Add-ons", vm.booking.addOnTotal)
            }
            Divider().overlay(T42.stroke)
            HStack {
                Text("Total").font(.headline).foregroundStyle(T42.textPrimary)
                Spacer()
                Text(vm.booking.total.formatted(.currency(code: "USD")))
                    .font(T42.display(22))
                    .foregroundStyle(T42.gold)
            }
        }
        .t42Card(padding: 18)
    }

    private func priceRow(_ label: String, _ amount: Decimal) -> some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(T42.textSecondary)
            Spacer()
            Text(amount.formatted(.currency(code: "USD")))
                .font(.subheadline)
                .foregroundStyle(T42.textPrimary)
        }
    }

    private var confirmButton: some View {
        Button {
            Task { await vm.confirm(into: appState) }
        } label: {
            HStack(spacing: 8) {
                if vm.isConfirming {
                    ProgressView().tint(T42.onGold)
                    Text("Booking...")
                } else {
                    Image(systemName: "checkmark.seal.fill")
                    Text("Confirm & Book · \(vm.booking.total.formatted(.currency(code: "USD")))")
                }
            }
        }
        .buttonStyle(T42PrimaryButtonStyle())
        .disabled(vm.isConfirming)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(T42.background.opacity(0.92))
    }
}

struct AddOnRow: View {
    let addOn: AddOn
    let isSelected: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 14) {
                Image(systemName: addOn.kind.icon)
                    .font(.title3)
                    .foregroundStyle(T42.purple)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(T42.purple.opacity(0.15)))

                VStack(alignment: .leading, spacing: 3) {
                    Text(addOn.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(T42.textPrimary)
                    Text(addOn.detail)
                        .font(.caption)
                        .foregroundStyle(T42.textSecondary)
                    PartnerBadge(provider: addOn.provider)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    Text(addOn.price.formatted(.currency(code: "USD")))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(T42.gold)
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? T42.gold : T42.textSecondary)
                }
            }
            .t42Card(padding: 14)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isSelected ? T42.gold.opacity(0.6) : .clear, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}

struct BookingConfirmedView: View {
    let booking: DateBooking

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 76))
                .foregroundStyle(T42.goldGradient)
            Text("It's a date.")
                .font(T42.display(34))
                .foregroundStyle(T42.textPrimary)
            Text("\(booking.experience.venueName) · \(booking.scheduledFor.formatted(date: .abbreviated, time: .shortened))")
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)
            if let code = booking.confirmationCode {
                Text("Confirmation \(code)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(T42.purple)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(T42.purple.opacity(0.15)))
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
