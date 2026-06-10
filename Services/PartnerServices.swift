import Foundation

struct ReservationConfirmation: Codable, Hashable {
    var code: String
    var venueName: String
    var partySize: Int
    var time: Date
}

// MARK: - Dining (OpenTable, inKind)

protocol RestaurantBookingService {
    func searchVenues(category: ExperienceCategory, budget: ClosedRange<Int>, around city: String) async throws -> [Experience]
    func reserve(_ experience: Experience, at time: Date, partySize: Int) async throws -> ReservationConfirmation
}

struct OpenTableService: RestaurantBookingService {
    func searchVenues(category: ExperienceCategory, budget: ClosedRange<Int>, around city: String) async throws -> [Experience] {
        try await Task.sleep(for: .milliseconds(400))
        return SampleData.experiences.filter { $0.category == category }
    }

    func reserve(_ experience: Experience, at time: Date, partySize: Int) async throws -> ReservationConfirmation {
        try await Task.sleep(for: .milliseconds(500))
        return ReservationConfirmation(
            code: "OT-\(Int.random(in: 10_000...99_999))",
            venueName: experience.venueName,
            partySize: partySize,
            time: time)
    }
}

struct InKindService {
    func openTab(for booking: DateBooking) async throws -> URL {
        try await Task.sleep(for: .milliseconds(300))
        return URL(string: "https://app.inkind.com/tab/\(booking.id.uuidString)")!
    }
}

// MARK: - Activities (Airbnb Experiences, Groupon)

protocol ActivityService {
    func curatedActivities(category: ExperienceCategory, budget: ClosedRange<Int>) async throws -> [Experience]
}

struct AirbnbExperiencesService: ActivityService {
    func curatedActivities(category: ExperienceCategory, budget: ClosedRange<Int>) async throws -> [Experience] {
        try await Task.sleep(for: .milliseconds(400))
        return SampleData.experiences.filter {
            $0.provider == .airbnbExperiences || $0.category == category
        }
    }
}

struct GrouponService: ActivityService {
    func curatedActivities(category: ExperienceCategory, budget: ClosedRange<Int>) async throws -> [Experience] {
        try await Task.sleep(for: .milliseconds(400))
        return SampleData.experiences.filter { $0.category == category }
    }
}

// MARK: - Transportation (Lyft)

struct LyftService {
    struct RideQuote: Codable, Hashable {
        var tier: String
        var price: Decimal
        var etaMinutes: Int
    }

    func quote(to address: String) async throws -> RideQuote {
        try await Task.sleep(for: .milliseconds(300))
        return RideQuote(tier: "Lyft Black", price: 24, etaMinutes: 6)
    }

    func schedule(_ quote: RideQuote, pickupAt: Date) async throws -> String {
        try await Task.sleep(for: .milliseconds(300))
        return "LYFT-\(Int.random(in: 100_000...999_999))"
    }
}

// MARK: - Gifting (1-800-Flowers)

struct FlowersService {
    func catalog() async throws -> [AddOn] {
        try await Task.sleep(for: .milliseconds(200))
        return SampleData.addOns.filter { $0.kind == .gifting }
    }

    func order(_ addOn: AddOn, deliverTo address: String, by time: Date) async throws -> String {
        try await Task.sleep(for: .milliseconds(400))
        return "FLW-\(Int.random(in: 100_000...999_999))"
    }
}
