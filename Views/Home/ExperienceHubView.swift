import SwiftUI

struct ExperienceHubView: View {
    @Environment(AppState.self) private var appState
    @State private var vm = HomeViewModel()
    @State private var ratingBooking: DateBooking?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    greeting
                    planCard
                    recommendedSection
                    lastDateSection
                }
                .padding(20)
            }
            .t42Screen()
            .navigationTitle("Table for 2")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task { vm.load(for: appState.currentUser) }
        .sheet(item: $ratingBooking) { booking in
            PostDateFeedbackView(booking: booking)
                .presentationDetents([.large])
        }
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Good evening, \(appState.currentUser.firstName)")
                .font(T42.display(30))
                .foregroundStyle(T42.textPrimary)
            Text(appState.currentUser.city)
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)
        }
    }

    private var planCard: some View {
        NavigationLink {
            ExperienceSelectionView()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(T42.gold)
                Text("Plan another date")
                    .font(T42.display(24))
                    .foregroundStyle(T42.textPrimary)
                Text("Choose an experience, set the budget, and meet someone who already said yes to the same evening.")
                    .font(.subheadline)
                    .foregroundStyle(T42.textSecondary)
                HStack {
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title)
                        .foregroundStyle(T42.goldGradient)
                }
            }
            .t42Card(padding: 20)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(T42.gold.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var recommendedSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Recommended for you")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(vm.recommended) { experience in
                        NavigationLink {
                            ExperienceSelectionView(preselect: experience.category)
                        } label: {
                            ExperienceCard(experience: experience)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var lastDateSection: some View {
        if let last = appState.pastBookings.first {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(title: "Your last date")
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        MatchPhotoView(candidate: last.companion, initialsSize: 22)
                            .frame(width: 48, height: 48)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(last.companion.firstName) · \(last.experience.venueName)")
                                .font(.headline)
                                .foregroundStyle(T42.textPrimary)
                            Text(last.scheduledFor.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(T42.textSecondary)
                        }
                        Spacer()
                    }
                    Button("Rate your date") { ratingBooking = last }
                        .buttonStyle(T42GhostButtonStyle(tint: T42.gold))
                }
                .t42Card()
            }
        }
    }
}

struct ExperienceCard: View {
    let experience: Experience

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                T42.purpleGradient
                Image(systemName: experience.category.icon)
                    .font(.system(size: 40))
                    .foregroundStyle(.white.opacity(0.85))
            }
            .frame(height: 110)

            VStack(alignment: .leading, spacing: 8) {
                Text(experience.title)
                    .font(.headline)
                    .foregroundStyle(T42.textPrimary)
                    .lineLimit(2, reservesSpace: true)
                Text("\(experience.venueName) — \(experience.venueDetail)")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
                    .lineLimit(1)
                HStack {
                    TierBadge(tier: experience.packageTier)
                    Spacer()
                    PartnerBadge(provider: experience.provider)
                }
            }
            .padding(14)
            .background(T42.surface)
        }
        .frame(width: 250)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(T42.stroke, lineWidth: 1))
    }
}
