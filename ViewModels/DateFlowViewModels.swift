import Foundation
import Observation

// MARK: - Chat (1-hour decision window)

@Observable
final class ChatViewModel {
    var session: MatchChatSession
    var draft = ""

    init(session: MatchChatSession) {
        self.session = session
    }

    func remaining(at now: Date) -> TimeInterval {
        max(0, session.expiresAt.timeIntervalSince(now))
    }

    func countdownLabel(at now: Date) -> String {
        let s = Int(remaining(at: now))
        return String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }

    func isUrgent(at now: Date) -> Bool {
        remaining(at: now) < 10 * 60
    }

    func refreshExpiry(at now: Date) {
        if session.state == .countdown, remaining(at: now) == 0 {
            session.state = .expired
        }
    }

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, session.state == .countdown else { return }
        session.messages.append(ChatMessage(isFromCurrentUser: true, text: text))
        draft = ""
        autoReply()
    }

    private func autoReply() {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            guard session.state == .countdown else { return }
            session.messages.append(ChatMessage(
                isFromCurrentUser: false,
                text: "Sounds perfect — lock it in before our timer runs out"))
        }
    }
}

// MARK: - Review & Confirm

@Observable
final class BookingViewModel {
    var booking: DateBooking
    var availableAddOns: [AddOn] = SampleData.addOns
    var isConfirming = false
    var confirmed: DateBooking?

    init(session: MatchChatSession) {
        booking = DateBooking(
            experience: session.experience,
            companion: session.candidate,
            scheduledFor: session.proposedTime)
    }

    func isSelected(_ addOn: AddOn) -> Bool {
        booking.selectedAddOns.contains(addOn)
    }

    func toggle(_ addOn: AddOn) {
        if let i = booking.selectedAddOns.firstIndex(of: addOn) {
            booking.selectedAddOns.remove(at: i)
        } else {
            booking.selectedAddOns.append(addOn)
        }
    }

    @MainActor
    func confirm(into appState: AppState) async {
        isConfirming = true
        defer { isConfirming = false }
        guard let result = try? await BookingService.shared.confirm(booking) else { return }
        confirmed = result
        appState.confirm(result)
    }
}

// MARK: - Live Date Mode

@Observable
final class LiveDateViewModel {
    static let checkInWindow: TimeInterval = 30 * 60

    let booking: DateBooking
    let trustedContact: TrustedContact?

    private(set) var isSharingLocation = false
    var checkInEndsAt: Date
    private(set) var sosTriggered = false
    private(set) var missedCheckIn = false

    init(booking: DateBooking, trustedContact: TrustedContact?) {
        self.booking = booking
        self.trustedContact = trustedContact
        self.checkInEndsAt = Date.now.addingTimeInterval(Self.checkInWindow)
    }

    func setLocationSharing(_ on: Bool) {
        guard on != isSharingLocation else { return }
        isSharingLocation = on
        if on, let trustedContact {
            SafetyService.shared.startLocationShare(with: trustedContact)
        } else {
            SafetyService.shared.stopLocationShare()
        }
    }

    func checkInRemaining(at now: Date) -> TimeInterval {
        max(0, checkInEndsAt.timeIntervalSince(now))
    }

    func checkInProgress(at now: Date) -> Double {
        checkInRemaining(at: now) / Self.checkInWindow
    }

    func checkInLabel(at now: Date) -> String {
        let s = Int(checkInRemaining(at: now))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    func refreshCheckIn(at now: Date) {
        if !missedCheckIn, checkInRemaining(at: now) == 0 {
            missedCheckIn = true
            SafetyService.shared.sendCheckInReminder()
        }
    }

    func confirmSafe() {
        missedCheckIn = false
        checkInEndsAt = Date.now.addingTimeInterval(Self.checkInWindow)
    }

    func triggerSOS() {
        sosTriggered = true
        SafetyService.shared.triggerSOS(from: booking)
    }
}

// MARK: - Post-Date Feedback

@Observable
final class FeedbackViewModel {
    var feedback: PostDateFeedback
    var submitted = false

    init(booking: DateBooking) {
        feedback = PostDateFeedback(bookingID: booking.id)
    }

    var canSubmit: Bool {
        feedback.dateRating > 0
            && feedback.experienceRating > 0
            && feedback.wouldSeeAgain != nil
    }

    func toggleVibe(_ vibe: VibeTag) {
        if feedback.vibes.contains(vibe) { feedback.vibes.remove(vibe) }
        else { feedback.vibes.insert(vibe) }
    }

    func submit(consent: ConsentSettings) {
        AnalyticsService.shared.track(
            "post_date_feedback",
            props: ["see_again": feedback.wouldSeeAgain?.rawValue ?? ""],
            consent: consent)
        submitted = true
    }
}
