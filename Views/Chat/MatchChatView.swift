import SwiftUI

struct MatchChatView: View {
    @Environment(AppState.self) private var appState
    @State private var vm: ChatViewModel
    @State private var reviewSession: MatchChatSession?
    @FocusState private var inputFocused: Bool

    init(session: MatchChatSession) {
        _vm = State(initialValue: ChatViewModel(session: session))
    }

    var body: some View {
        VStack(spacing: 0) {
            countdownHeader
            datePlanCard
            messageList

            switch vm.session.state {
            case .countdown:
                reviewCTA
                inputBar
            case .dateConfirmed:
                confirmedBanner
            case .expired:
                expiredBanner
            }
        }
        .t42Screen()
        .navigationTitle(vm.session.candidate.firstName)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: vm.session) {
            appState.activeChatSession = vm.session
        }
        .navigationDestination(item: $reviewSession) { session in
            ReviewConfirmView(session: session)
        }
    }

    private var countdownHeader: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let urgent = vm.isUrgent(at: context.date)
            VStack(spacing: 6) {
                CountdownPill(label: vm.countdownLabel(at: context.date), urgent: urgent)
                Text(urgent
                     ? "Time's almost up — make the call."
                     : "Lock in your plans before the window closes.")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(T42.surface.opacity(0.7))
            .onChange(of: context.date) {
                vm.refreshExpiry(at: context.date)
            }
        }
    }

    private var datePlanCard: some View {
        HStack(spacing: 12) {
            Image(systemName: vm.session.experience.category.icon)
                .font(.title3)
                .foregroundStyle(T42.goldGradient)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(vm.session.experience.title) · \(vm.session.experience.venueName)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(T42.textPrimary)
                    .lineLimit(1)
                Text(vm.session.proposedTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
            }
            Spacer()
            PartnerBadge(provider: vm.session.experience.provider)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(T42.surfaceRaised)
    }

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(vm.session.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                }
                .padding(16)
            }
            .onChange(of: vm.session.messages.count) {
                if let last = vm.session.messages.last {
                    withAnimation(.snappy) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var reviewCTA: some View {
        Button {
            reviewSession = vm.session
        } label: {
            Label("Review & Confirm Date", systemImage: "checkmark.seal.fill")
        }
        .buttonStyle(T42PrimaryButtonStyle())
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Say something charming...", text: $vm.draft, axis: .vertical)
                .focused($inputFocused)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 22).fill(T42.surfaceRaised))
                .foregroundStyle(T42.textPrimary)

            Button {
                vm.send()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.headline)
                    .foregroundStyle(T42.onGold)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(T42.goldGradient))
            }
            .disabled(vm.draft.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }

    private var confirmedBanner: some View {
        Label("Date confirmed — see it in Bookings.", systemImage: "checkmark.seal.fill")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(T42.success)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(T42.success.opacity(0.12))
    }

    private var expiredBanner: some View {
        VStack(spacing: 10) {
            Label("The hour has passed.", systemImage: "hourglass.bottomhalf.filled")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(T42.textSecondary)
            Text("No hard feelings — pick a new experience and we'll curate a fresh table.")
                .font(.caption)
                .foregroundStyle(T42.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(T42.surface)
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isFromCurrentUser { Spacer(minLength: 48) }
            Text(message.text)
                .font(.body)
                .foregroundStyle(message.isFromCurrentUser ? T42.onGold : T42.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(message.isFromCurrentUser
                              ? AnyShapeStyle(T42.goldGradient)
                              : AnyShapeStyle(T42.surfaceRaised)))
            if !message.isFromCurrentUser { Spacer(minLength: 48) }
        }
    }
}
