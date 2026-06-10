import Foundation

// MARK: - Identity

enum Gender: String, Codable, CaseIterable, Identifiable, Hashable {
    case man = "Man"
    case woman = "Woman"
    case nonBinary = "Non-Binary"
    var id: String { rawValue }
}

enum InterestTag: String, Codable, CaseIterable, Identifiable, Hashable {
    case fineDining = "Fine Dining"
    case adventure = "Adventure"
    case liveMusic = "Live Music"
    case wellness = "Wellness"
    case artCulture = "Art & Culture"
    case wineBars = "Wine Bars"
    case outdoors = "Outdoors"
    case mixology = "Mixology"
    case theatre = "Theatre"
    case travel = "Travel"

    var id: String { rawValue }
    static let selectionLimit = 5
}

struct TrustedContact: Codable, Hashable {
    var name: String
    var phoneNumber: String
}

struct UserProfile: Identifiable, Codable, Hashable {
    var id = UUID()
    var firstName: String
    var age: Int
    var gender: Gender
    var interestedIn: Set<Gender>
    var preferredAgeRange: ClosedRange<Int>
    var city: String
    var profession: String
    var bio: String
    var interests: [InterestTag]
    var trustedContact: TrustedContact?
}

// MARK: - Experiences

enum ExperienceCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case fineDining = "Fine Dining"
    case adventure = "Adventure"
    case luxury = "Luxury"
    case custom = "Custom"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .fineDining: "fork.knife"
        case .adventure: "figure.hiking"
        case .luxury: "crown.fill"
        case .custom: "wand.and.stars"
        }
    }

    var tagline: String {
        switch self {
        case .fineDining: "Chef's tastings, omakase & wine pairings"
        case .adventure: "Balloon rides, hikes & hidden coves"
        case .luxury: "Private chefs, yachts & box seats"
        case .custom: "Design your own perfect evening"
        }
    }
}

enum ExperiencePackageTier: String, Codable, CaseIterable, Identifiable, Hashable {
    case entry = "Entry"
    case core = "Core"
    case premiumLuxury = "Premium Luxury"

    var id: String { rawValue }

    var displayRange: String {
        switch self {
        case .entry: "$200+"
        case .core: "$400 – $800"
        case .premiumLuxury: "$1,000+"
        }
    }

    static func tier(forBudgetCeiling ceiling: Int) -> ExperiencePackageTier {
        switch ceiling {
        case ..<400: .entry
        case ..<1000: .core
        default: .premiumLuxury
        }
    }
}

enum PartnerProvider: String, Codable, Hashable {
    case openTable = "OpenTable"
    case inKind = "inKind"
    case airbnbExperiences = "Airbnb Experiences"
    case groupon = "Groupon"
    case lyft = "Lyft"
    case oneEightHundredFlowers = "1-800-Flowers"
    case inHouse = "Table for 2"
}

struct Experience: Identifiable, Codable, Hashable {
    var id = UUID()
    var category: ExperienceCategory
    var title: String
    var venueName: String
    var venueDetail: String
    var address: String
    var summary: String
    var packageTier: ExperiencePackageTier
    var estimatedCost: Decimal
    var provider: PartnerProvider
}

struct ExperienceRequest: Codable, Hashable {
    var category: ExperienceCategory = .fineDining
    var budget: ClosedRange<Int> = 200...500
    var dateTime: Date = Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now
}

// MARK: - Matching

struct MatchCandidate: Identifiable, Codable, Hashable {
    var id = UUID()
    var firstName: String
    var age: Int
    var profession: String
    var bio: String
    var sharedInterests: [InterestTag]
    var compatibilityScore: Double

    var initials: String { String(firstName.prefix(1)) }
    var headline: String { "\(firstName), \(age)" }
}

struct CuratedMatchBatch: Codable, Hashable {
    static let maxCandidates = 3
    var request: ExperienceRequest
    var experience: Experience
    var candidates: [MatchCandidate]
}

// MARK: - Chat

struct ChatMessage: Identifiable, Codable, Hashable {
    var id = UUID()
    var isFromCurrentUser: Bool
    var text: String
    var sentAt = Date.now
}

enum ChatState: String, Codable, Hashable {
    case countdown
    case dateConfirmed
    case expired
}

struct MatchChatSession: Identifiable, Codable, Hashable {
    static let decisionWindow: TimeInterval = 60 * 60

    var id = UUID()
    var candidate: MatchCandidate
    var experience: Experience
    var proposedTime: Date
    var startedAt = Date.now
    var messages: [ChatMessage] = []
    var state: ChatState = .countdown

    var expiresAt: Date { startedAt.addingTimeInterval(Self.decisionWindow) }
}

// MARK: - Booking & add-ons marketplace

enum AddOnKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case gifting = "Gifting"
    case transportation = "Transportation"
    case memories = "Memories"
    var id: String { rawValue }

    var icon: String {
        switch self {
        case .gifting: "gift.fill"
        case .transportation: "car.fill"
        case .memories: "camera.fill"
        }
    }
}

struct AddOn: Identifiable, Codable, Hashable {
    var id = UUID()
    var kind: AddOnKind
    var title: String
    var detail: String
    var price: Decimal
    var provider: PartnerProvider
}

enum BookingStatus: String, Codable, Hashable {
    case draft, pendingPayment, confirmed, live, completed, cancelled
}

struct DateBooking: Identifiable, Codable, Hashable {
    var id = UUID()
    var experience: Experience
    var companion: MatchCandidate
    var scheduledFor: Date
    var selectedAddOns: [AddOn] = []
    var status: BookingStatus = .draft
    var confirmationCode: String?

    var addOnTotal: Decimal { selectedAddOns.reduce(0) { $0 + $1.price } }
    var total: Decimal { experience.estimatedCost + addOnTotal }
}

// MARK: - Post-date feedback

enum YesNoMaybe: String, Codable, CaseIterable, Identifiable, Hashable {
    case yes = "Yes", no = "No", maybe = "Maybe"
    var id: String { rawValue }
}

enum VibeTag: String, Codable, CaseIterable, Identifiable, Hashable {
    case greatConversation = "Great conversation"
    case chemistry = "Chemistry"
    case madeMeLaugh = "Made me laugh"
    case thoughtful = "Thoughtful"
    case ranLate = "Ran late"
    case lowEffort = "Low effort"
    var id: String { rawValue }
}

struct PostDateFeedback: Codable, Hashable {
    var bookingID: UUID
    var dateRating: Int = 0
    var experienceRating: Int = 0
    var vibes: Set<VibeTag> = []
    var wouldSeeAgain: YesNoMaybe?
}

// MARK: - Monetization & privacy

enum SubscriptionTier: String, Codable, CaseIterable, Identifiable, Hashable {
    case free = "Free"
    case silver = "Silver"
    case gold = "Gold"
    case diamond = "Diamond"

    var id: String { rawValue }

    var monthlyPrice: Decimal {
        switch self {
        case .free: 0
        case .silver: 14.99
        case .gold: 29.99
        case .diamond: 59.99
        }
    }

    var perks: [String] {
        switch self {
        case .free:
            ["Browse experiences", "1 curated batch per week"]
        case .silver:
            ["3 curated batches per week", "Standard reservations"]
        case .gold:
            ["Daily curated batches", "Priority reservations", "1 free add-on monthly"]
        case .diamond:
            ["Unlimited curated batches", "Concierge planning", "Premium Luxury access", "Member events"]
        }
    }
}

struct ConsentSettings: Codable, Hashable {
    var shareAnonymizedUsage = false
    var personalizedRecommendations = false
}
