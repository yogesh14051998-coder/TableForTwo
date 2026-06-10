import SwiftUI

struct SectionHeader: View {
    let title: String
    var body: some View {
        Text(title)
            .font(T42.display(22))
            .foregroundStyle(T42.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct TagChip: View {
    let label: String
    var systemImage: String? = nil
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage).font(.caption)
                }
                Text(label).font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? T42.onGold : T42.textPrimary)
            .background(
                Capsule().fill(isSelected
                    ? AnyShapeStyle(T42.goldGradient)
                    : AnyShapeStyle(T42.surfaceRaised)))
            .overlay(Capsule().stroke(isSelected ? .clear : T42.stroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct MatchPhotoView: View {
    let candidate: MatchCandidate
    var initialsSize: CGFloat = 64

    var body: some View {
        ZStack {
            T42.purpleGradient
            Circle()
                .fill(.white.opacity(0.08))
                .scaleEffect(1.6)
                .offset(x: 60, y: -80)
            Text(candidate.initials)
                .font(T42.display(initialsSize))
                .foregroundStyle(.white.opacity(0.92))
        }
    }
}

struct StarRatingView: View {
    @Binding var rating: Int

    var body: some View {
        HStack(spacing: 12) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.title2)
                    .foregroundStyle(star <= rating ? T42.gold : T42.textSecondary)
                    .onTapGesture { rating = star }
            }
        }
    }
}

struct PartnerBadge: View {
    let provider: PartnerProvider

    var body: some View {
        Text("via \(provider.rawValue)")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(T42.purple)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(T42.purple.opacity(0.15)))
    }
}

struct CountdownPill: View {
    let label: String
    var urgent = false

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "timer")
            Text(label).monospacedDigit()
        }
        .font(.footnote.weight(.bold))
        .foregroundStyle(urgent ? .white : T42.onGold)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Capsule().fill(urgent
            ? AnyShapeStyle(T42.danger)
            : AnyShapeStyle(T42.goldGradient)))
    }
}

struct TierBadge: View {
    let tier: ExperiencePackageTier

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "crown.fill").font(.caption2)
            Text("\(tier.rawValue) · \(tier.displayRange)")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(T42.gold)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(T42.gold.opacity(0.12)))
    }
}
