import SwiftUI

struct LiveDateSafetyView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var vm: LiveDateViewModel
    @State private var showSOSConfirm = false

    init(booking: DateBooking, trustedContact: TrustedContact?) {
        _vm = State(initialValue: LiveDateViewModel(
            booking: booking, trustedContact: trustedContact))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                header
                checkInRing
                locationCard
                sosSection
                endDateButton
            }
            .padding(20)
        }
        .t42Screen()
        .confirmationDialog(
            "Contact emergency services?",
            isPresented: $showSOSConfirm,
            titleVisibility: .visible) {
                Button("Call 911\(vm.trustedContact.map { " & alert \($0.name)" } ?? "")",
                       role: .destructive) {
                    vm.triggerSOS()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("We'll dial 911 and text your trusted contact the venue address.")
            }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Label("Live Date Mode", systemImage: "shield.lefthalf.filled")
                .font(.caption.weight(.bold))
                .foregroundStyle(T42.onGold)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(T42.goldGradient))

            Text(vm.booking.experience.venueName)
                .font(T42.display(26))
                .foregroundStyle(T42.textPrimary)
            Text("With \(vm.booking.companion.firstName) · \(vm.booking.experience.address)")
                .font(.caption)
                .foregroundStyle(T42.textSecondary)
                .multilineTextAlignment(.center)
            Text("Enjoy the evening — we've got your back.")
                .font(.footnote)
                .foregroundStyle(T42.purple)
        }
        .padding(.top, 12)
    }

    private var checkInRing: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(T42.surfaceRaised, lineWidth: 12)
                    Circle()
                        .trim(from: 0, to: vm.checkInProgress(at: context.date))
                        .stroke(
                            vm.checkInProgress(at: context.date) < 0.15
                                ? AnyShapeStyle(T42.danger)
                                : AnyShapeStyle(T42.goldGradient),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: vm.checkInProgress(at: context.date))

                    VStack(spacing: 4) {
                        Text(vm.checkInLabel(at: context.date))
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(T42.textPrimary)
                        Text("until check-in")
                            .font(.caption)
                            .foregroundStyle(T42.textSecondary)
                    }
                }
                .frame(width: 190, height: 190)
                .onChange(of: context.date) {
                    vm.refreshCheckIn(at: context.date)
                }

                if vm.missedCheckIn {
                    Text("Missed check-in — we've nudged your trusted contact.")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(T42.danger)
                }

                Button {
                    withAnimation(.snappy) { vm.confirmSafe() }
                } label: {
                    Label("I'm Safe — Reset Timer", systemImage: "checkmark.shield.fill")
                }
                .buttonStyle(T42GhostButtonStyle(tint: T42.success))
            }
        }
        .t42Card(padding: 22)
    }

    private var locationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: Binding(
                get: { vm.isSharingLocation },
                set: { vm.setLocationSharing($0) })) {
                    Label("Share My Location", systemImage: "location.fill")
                        .font(.headline)
                        .foregroundStyle(T42.textPrimary)
                }
                .tint(T42.purple)

            if let contact = vm.trustedContact {
                HStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .foregroundStyle(T42.purple)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(contact.name)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(T42.textPrimary)
                        Text(vm.isSharingLocation
                             ? "Seeing your live location now"
                             : "Will see your live location when enabled")
                            .font(.caption)
                            .foregroundStyle(T42.textSecondary)
                    }
                }
            } else {
                Text("Add a trusted contact in your Profile to enable live sharing.")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
            }
        }
        .t42Card(padding: 18)
    }

    private var sosSection: some View {
        VStack(spacing: 12) {
            Button {
                showSOSConfirm = true
            } label: {
                VStack(spacing: 4) {
                    Text("SOS")
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                    Text("EMERGENCY")
                        .font(.caption2.weight(.bold))
                        .tracking(2)
                }
                .foregroundStyle(.white)
                .frame(width: 132, height: 132)
                .background(
                    Circle().fill(T42.danger)
                        .shadow(color: T42.danger.opacity(0.55), radius: 22))
            }
            .buttonStyle(.plain)

            Text(vm.sosTriggered
                 ? "Help is on the way. Stay where staff can see you."
                 : "One tap connects you to emergency services.")
                .font(.caption)
                .foregroundStyle(vm.sosTriggered ? T42.danger : T42.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 8)
    }

    private var endDateButton: some View {
        Button("End Date & Leave Safe Mode") {
            appState.completeLiveDate()
            dismiss()
        }
        .buttonStyle(T42GhostButtonStyle())
    }
}
