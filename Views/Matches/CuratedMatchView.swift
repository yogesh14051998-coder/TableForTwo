import SwiftUI

struct CuratedMatchView: View {
    @Environment(AppState.self) private var appState
    @State private var vm: MatchQueueViewModel
    @State private var session: MatchChatSession?

    init(batch: CuratedMatchBatch) {
        _vm = State(initialValue: MatchQueueViewModel(batch: batch))
    }

    var body: some View {
        VStack(spacing: 18) {
            header

            if let candidate = vm.current {
                MatchCard(candidate: candidate)
                    .id(candidate.id)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)))

                actions(for: candidate)
            }

            Text("Three curated matches. No endless swiping.")
                .font(.caption)
                .foregroundStyle(T42.textSecondary)
        }
        .padding(20)
        .t42Screen()
        .navigationTitle("Curated Matches")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $session) { session in
            MatchChatView(session: session)
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("They already said yes to")
                .font(.caption)
                .foregroundStyle(T42.textSecondary)
                .textCase(.uppercase)
            Text("\(vm.batch.experience.title) · \(vm.batch.experience.venueName)")
                .font(T42.display(19))
                .foregroundStyle(T42.textPrimary)
                .multilineTextAlignment(.center)
            Text(vm.position)
                .font(.caption.weight(.bold))
                .foregroundStyle(T42.onGold)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(T42.goldGradient))
        }
    }

    private func actions(for candidate: MatchCandidate) -> some View {
        VStack(spacing: 10) {
            Button {
                session = appState.startChat(with: candidate, from: vm.batch)
            } label: {
                Label("Invite to Date", systemImage: "envelope.open.fill")
            }
            .buttonStyle(T42PrimaryButtonStyle())

            if vm.hasMore {
                Button("Next Match") {
                    withAnimation(.snappy) { vm.next() }
                }
                .buttonStyle(T42GhostButtonStyle())
            } else {
                Text("That's your three — quality over quantity.")
                    .font(.footnote)
                    .foregroundStyle(T42.purple)
                    .padding(.vertical, 12)
            }
        }
    }
}

struct MatchCard: View {
    let candidate: MatchCandidate

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MatchPhotoView(candidate: candidate)
                .frame(height: 280)
                .overlay(alignment: .bottomLeading) { nameOverlay }
                .overlay(alignment: .topTrailing) { compatibilityBadge }

            VStack(alignment: .leading, spacing: 12) {
                Label(candidate.profession, systemImage: "briefcase.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(T42.gold)

                Text("\"\(candidate.bio)\"")
                    .font(.body)
                    .foregroundStyle(T42.textPrimary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(candidate.sharedInterests) { tag in
                            Text(tag.rawValue)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(T42.purple)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(T42.purple.opacity(0.15)))
                        }
                    }
                }
            }
            .padding(16)
            .background(T42.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(T42.gold.opacity(0.4), lineWidth: 1))
        .shadow(color: .black.opacity(0.5), radius: 24, y: 12)
    }

    private var nameOverlay: some View {
        Text(candidate.headline)
            .font(T42.display(30))
            .foregroundStyle(.white)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(colors: [.clear, .black.opacity(0.65)],
                               startPoint: .top, endPoint: .bottom))
    }

    private var compatibilityBadge: some View {
        Label("\(Int(candidate.compatibilityScore * 100))% aligned", systemImage: "sparkles")
            .font(.caption.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(.black.opacity(0.45)))
            .padding(12)
    }
}
