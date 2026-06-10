import Foundation

enum SampleData {

    static let currentUser = UserProfile(
        firstName: "Jordan",
        age: 31,
        gender: .man,
        interestedIn: [.woman],
        preferredAgeRange: 26...35,
        city: "Los Angeles, CA",
        profession: "Product Designer",
        bio: "Believer in great food and better company.",
        interests: [.fineDining, .liveMusic, .artCulture],
        trustedContact: TrustedContact(name: "Sam Rivera", phoneNumber: "+1 (310) 555-0192"))

    // MARK: Experiences

    static let kaitoOmakase = Experience(
        category: .fineDining,
        title: "Omakase & Cocktail Pairing",
        venueName: "Kaito Downtown",
        venueDetail: "Sushi & Cocktail Bar",
        address: "643 S Olive St, Los Angeles, CA",
        summary: "A 12-course chef's counter omakase with paired Japanese cocktails.",
        packageTier: .core,
        estimatedCost: 420,
        provider: .openTable)

    static let experiences: [Experience] = [
        kaitoOmakase,
        Experience(
            category: .fineDining,
            title: "Chef's Tasting on the Terrace",
            venueName: "Lumiere",
            venueDetail: "Modern French",
            address: "8500 Sunset Blvd, West Hollywood, CA",
            summary: "Seven courses under string lights with a dedicated sommelier.",
            packageTier: .premiumLuxury,
            estimatedCost: 1150,
            provider: .inKind),
        Experience(
            category: .adventure,
            title: "Sunrise Hot-Air Balloon & Brunch",
            venueName: "Temecula Valley",
            venueDetail: "Wine Country Flight",
            address: "Temecula, CA",
            summary: "A private basket over the vineyards, landing at a champagne brunch.",
            packageTier: .core,
            estimatedCost: 540,
            provider: .airbnbExperiences),
        Experience(
            category: .luxury,
            title: "Private Marina Sunset Sail",
            venueName: "Marina del Rey",
            venueDetail: "Crewed 40-ft Sloop",
            address: "Marina del Rey, CA",
            summary: "Two hours on the water with a captain, charcuterie, and a playlist you control.",
            packageTier: .premiumLuxury,
            estimatedCost: 1300,
            provider: .groupon),
        Experience(
            category: .custom,
            title: "Gallery Crawl & Listening Bar",
            venueName: "Arts District",
            venueDetail: "Self-Designed Evening",
            address: "Arts District, Los Angeles, CA",
            summary: "Three galleries, one natural-wine bar, and a vinyl listening room finale.",
            packageTier: .entry,
            estimatedCost: 240,
            provider: .inHouse),
    ]

    // MARK: Curated candidates

    static let matchCandidates: [MatchCandidate] = [
        MatchCandidate(
            firstName: "Alyssa", age: 29, profession: "Art Director",
            bio: "Loves wine bars and chef's tasting menus.",
            sharedInterests: [.fineDining, .wineBars, .artCulture],
            compatibilityScore: 0.93),
        MatchCandidate(
            firstName: "Maya", age: 28, profession: "Architect",
            bio: "Gallery hopper with a soft spot for omakase.",
            sharedInterests: [.artCulture, .fineDining],
            compatibilityScore: 0.88),
        MatchCandidate(
            firstName: "Elena", age: 32, profession: "Sommelier",
            bio: "Will absolutely judge the wine list — kindly.",
            sharedInterests: [.wineBars, .travel],
            compatibilityScore: 0.86),
    ]

    // MARK: Add-ons marketplace

    static let addOns: [AddOn] = [
        AddOn(kind: .gifting,
              title: "Hand-Tied Seasonal Bouquet",
              detail: "Delivered to the table before you arrive",
              price: 65, provider: .oneEightHundredFlowers),
        AddOn(kind: .transportation,
              title: "Lyft Black, Both Ways",
              detail: "Door-to-door for you and your date",
              price: 48, provider: .lyft),
        AddOn(kind: .memories,
              title: "Golden-Hour Photographer",
              detail: "30 discreet minutes, 15 edited shots",
              price: 120, provider: .inHouse),
    ]

    // MARK: Bookings

    static let upcomingBooking = DateBooking(
        experience: kaitoOmakase,
        companion: matchCandidates[0],
        scheduledFor: Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now,
        selectedAddOns: [addOns[0]],
        status: .confirmed,
        confirmationCode: "T42-8H3KQ")

    static let pastBookings: [DateBooking] = [
        DateBooking(
            experience: experiences[4],
            companion: matchCandidates[1],
            scheduledFor: Calendar.current.date(byAdding: .day, value: -9, to: .now) ?? .now,
            selectedAddOns: [],
            status: .completed,
            confirmationCode: "T42-2KX0P"),
    ]

    // MARK: Chat

    static func chatSession() -> MatchChatSession {
        var session = MatchChatSession(
            candidate: matchCandidates[0],
            experience: kaitoOmakase,
            proposedTime: upcomingBooking.scheduledFor)
        session.messages = [
            ChatMessage(isFromCurrentUser: false,
                        text: "Okay, Kaito's omakase has been on my list forever"),
            ChatMessage(isFromCurrentUser: true,
                        text: "Then it's settled — counter seats, Friday at 8?"),
        ]
        return session
    }
}
