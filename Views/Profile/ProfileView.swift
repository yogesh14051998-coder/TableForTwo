import SwiftUI

struct ProfileView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var appState = appState

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    profileCard
                    membershipSection
                    privacySection
                    safetySection
                }
                .padding(20)
            }
            .t42Screen()
            .navigationTitle("Table for 2+")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var profileCard: some View {
        let user = appState.currentUser
        return HStack(spacing: 14) {
            ZStack {
                T42.purpleGradient
                Text(String(user.firstName.prefix(1)))
                    .font(T42.display(30))
                    .foregroundStyle(.white)
            }
            .frame(width: 64, height: 64)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text("\(user.firstName), \(user.age)")
                    .font(T42.display(22))
                    .foregroundStyle(T42.textPrimary)
                Text("\(user.profession) · \(user.city)")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
                Text("Member tier: \(appState.subscription.rawValue)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(T42.gold)
            }
            Spacer()
        }
        .t42Card(padding: 16)
    }

    private var membershipSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Membership")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach([SubscriptionTier.silver, .gold, .diamond]) { tier in
                        TierCard(tier: tier, isCurrent: appState.subscription == tier) {
                            appState.subscription = tier
                        }
                    }
                }
            }
        }
    }

    private var privacySection: some View {
        @Bindable var appState = appState
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Privacy & data")
            VStack(alignment: .leading, spacing: 16) {
                Toggle("Share anonymized usage data", isOn: $appState.consent.shareAnonymizedUsage)
                Toggle("Personalized recommendations", isOn: $appState.consent.personalizedRecommendations)
                Text("Data is anonymized, consent-based, and only used to improve match quality. Withdraw any time.")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
            }
            .tint(T42.purple)
            .foregroundStyle(T42.textPrimary)
            .t42Card(padding: 18)
        }
    }

    private var safetySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Safety")
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.badge.checkmark")
                    .font(.title3)
                    .foregroundStyle(T42.success)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Trusted contact")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(T42.textPrimary)
                    Text(appState.currentUser.trustedContact?.name
                         ?? "Not set — add one to enable Live Date Mode sharing")
                        .font(.caption)
                        .foregroundStyle(T42.textSecondary)
                }
                Spacer()
            }
            .t42Card(padding: 16)
        }
    }
}

private struct TierCard: View {
    let tier: SubscriptionTier
    let isCurrent: Bool
    let choose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundStyle(tier == .diamond
                        ? AnyShapeStyle(T42.purpleGradient)
                        : AnyShapeStyle(T42.goldGradient))
                Text(tier.rawValue)
                    .font(T42.display(20))
                    .foregroundStyle(T42.textPrimary)
                Spacer()
            }

            Text("\(tier.monthlyPrice.formatted(.currency(code: "USD")))/mo")
                .font(.headline)
                .foregroundStyle(T42.gold)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(tier.perks, id: \.self) { perk in
                    Label(perk, systemImage: "checkmark")
                        .font(.caption)
                        .foregroundStyle(T42.textSecondary)
                }
            }

            Spacer(minLength: 0)

            Button(isCurrent ? "Current Plan" : "Choose \(tier.rawValue)") {
                choose()
            }
            .buttonStyle(T42PrimaryButtonStyle())
            .disabled(isCurrent)
            .opacity(isCurrent ? 0.5 : 1)
        }
        .padding(16)
        .frame(width: 230, height: 280, alignment: .top)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(T42.surface))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(isCurrent ? T42.gold : T42.stroke, lineWidth: isCurrent ? 1.5 : 1))
    }
}
