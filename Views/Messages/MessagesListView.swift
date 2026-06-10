import SwiftUI

struct MessagesListView: View {
    @Environment(AppState.self) private var appState

    private var allSessions: [MatchChatSession] {
        var sessions: [MatchChatSession] = []
        if let active = appState.activeChatSession { sessions.append(active) }
        sessions.append(contentsOf: appState.archivedChats)
        return sessions
    }

    var body: some View {
        NavigationStack {
            Group {
                if allSessions.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(allSessions) { session in
                                NavigationLink(value: session) {
                                    ChatRow(session: session)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .t42Screen()
            .navigationTitle("Messages")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: MatchChatSession.self) { session in
                MatchChatView(session: session)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 52))
                .foregroundStyle(T42.purple)
            Text("No conversations yet")
                .font(T42.display(22))
                .foregroundStyle(T42.textPrimary)
            Text("Pick an experience to meet someone at the table — chats live here once you invite a match.")
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

private struct ChatRow: View {
    let session: MatchChatSession

    var body: some View {
        HStack(spacing: 12) {
            MatchPhotoView(candidate: session.candidate, initialsSize: 24)
                .frame(width: 54, height: 54)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(session.candidate.headline)
                    .font(.headline)
                    .foregroundStyle(T42.textPrimary)
                Text(session.messages.last?.text ?? "Say hello — the clock is ticking.")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            trailingBadge
        }
        .t42Card(padding: 12)
    }

    @ViewBuilder
    private var trailingBadge: some View {
        switch session.state {
        case .countdown:
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let remaining = max(0, Int(session.expiresAt.timeIntervalSince(context.date)))
                CountdownPill(
                    label: String(format: "%02d:%02d", remaining / 60, remaining % 60),
                    urgent: remaining < 10 * 60)
            }
        case .dateConfirmed:
            Image(systemName: "checkmark.seal.fill")
                .foregroundStyle(T42.success)
        case .expired:
            Image(systemName: "hourglass.bottomhalf.filled")
                .foregroundStyle(T42.textSecondary)
        }
    }
}
