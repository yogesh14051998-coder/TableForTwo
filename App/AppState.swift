import Foundation
import Observation

@Observable
final class AppState {

    // MARK: Identity
    var currentUser: UserProfile = SampleData.currentUser
    var hasCompletedOnboarding = false

    // MARK: Active date flow
    var activeChatSession: MatchChatSession?
    var liveDate: DateBooking?

    // MARK: History & retention
    var upcomingBookings: [DateBooking] = [SampleData.upcomingBooking]
    var pastBookings: [DateBooking] = SampleData.pastBookings
    var archivedChats: [MatchChatSession] = []

    // MARK: Monetization & privacy
    var subscription: SubscriptionTier = .free
    var consent = ConsentSettings()

    // MARK: - Flow helpers

    func startChat(with candidate: MatchCandidate, from batch: CuratedMatchBatch) -> MatchChatSession {
        if let current = activeChatSession {
            archivedChats.insert(current, at: 0)
        }
        let session = MatchChatSession(
            candidate: candidate,
            experience: batch.experience,
            proposedTime: batch.request.dateTime)
        activeChatSession = session
        AnalyticsService.shared.track("match_invited", consent: consent)
        return session
    }

    func confirm(_ booking: DateBooking) {
        upcomingBookings.insert(booking, at: 0)
        if var session = activeChatSession {
            session.state = .dateConfirmed
            activeChatSession = session
        }
        AnalyticsService.shared.track("date_confirmed", consent: consent)
    }

    func startLiveDate(_ booking: DateBooking) {
        var live = booking
        live.status = .live
        liveDate = live
        AnalyticsService.shared.track("live_date_started", consent: consent)
    }

    func completeLiveDate() {
        guard var done = liveDate else { return }
        done.status = .completed
        upcomingBookings.removeAll { $0.id == done.id }
        pastBookings.insert(done, at: 0)
        liveDate = nil
    }
}
