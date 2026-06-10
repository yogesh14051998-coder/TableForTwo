import Foundation

// MARK: - Matching

struct MatchService {
    static let shared = MatchService()

    private let openTable = OpenTableService()
    private let airbnb = AirbnbExperiencesService()
    private let groupon = GrouponService()

    func curatedBatch(for request: ExperienceRequest, user: UserProfile) async throws -> CuratedMatchBatch {
        let pool: [Experience]
        switch request.category {
        case .fineDining:
            pool = try await openTable.searchVenues(category: .fineDining, budget: request.budget, around: user.city)
        case .adventure:
            pool = try await airbnb.curatedActivities(category: .adventure, budget: request.budget)
        case .luxury, .custom:
            pool = try await groupon.curatedActivities(category: request.category, budget: request.budget)
        }
        let experience = pool.first ?? SampleData.kaitoOmakase

        let candidates = Array(
            SampleData.matchCandidates
                .sorted { $0.compatibilityScore > $1.compatibilityScore }
                .prefix(CuratedMatchBatch.maxCandidates))

        return CuratedMatchBatch(request: request, experience: experience, candidates: candidates)
    }

    func recommendations(for user: UserProfile) -> [Experience] {
        SampleData.experiences
    }
}

// MARK: - Booking

struct BookingService {
    static let shared = BookingService()

    private let openTable = OpenTableService()
    private let lyft = LyftService()
    private let flowers = FlowersService()

    func confirm(_ draft: DateBooking) async throws -> DateBooking {
        var booking = draft

        let reservation = try await openTable.reserve(draft.experience, at: draft.scheduledFor, partySize: 2)
        booking.confirmationCode = reservation.code

        for addOn in draft.selectedAddOns {
            switch addOn.kind {
            case .gifting:
                _ = try await flowers.order(addOn, deliverTo: draft.experience.address, by: draft.scheduledFor)
            case .transportation:
                let quote = try await lyft.quote(to: draft.experience.address)
                _ = try await lyft.schedule(quote, pickupAt: draft.scheduledFor.addingTimeInterval(-45 * 60))
            case .memories:
                break
            }
        }

        booking.status = .confirmed
        return booking
    }
}

// MARK: - Trust & Safety

final class SafetyService {
    static let shared = SafetyService()

    func startLocationShare(with contact: TrustedContact) {
        print("Sharing live location with \(contact.name)")
    }

    func stopLocationShare() {
        print("Location share ended")
    }

    func sendCheckInReminder() {
        print("Check-in window lapsed")
    }

    func triggerSOS(from booking: DateBooking?) {
        let venue = booking.map { " at \($0.experience.venueName)" } ?? ""
        print("SOS triggered\(venue)")
    }
}

// MARK: - Analytics

final class AnalyticsService {
    static let shared = AnalyticsService()

    func track(_ event: String, props: [String: String] = [:], consent: ConsentSettings) {
        guard consent.shareAnonymizedUsage else { return }
        print("analytics: \(event) \(props)")
    }
}
