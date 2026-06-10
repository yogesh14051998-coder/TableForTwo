import Foundation
import Observation

// MARK: - Experience Selection

@Observable
final class ExperienceSelectionViewModel {
    var category: ExperienceCategory = .fineDining
    var budget: ClosedRange<Int> = 200...500
    var dateTime: Date = Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now
    var isSearching = false

    static let budgetPresets: [ClosedRange<Int>] = [
        100...200, 200...500, 500...1000, 1000...2500,
    ]

    static func label(for range: ClosedRange<Int>) -> String {
        range.upperBound >= 2500
            ? "$\(range.lowerBound.formatted())+"
            : "$\(range.lowerBound.formatted()) – $\(range.upperBound.formatted())"
    }

    var packageTier: ExperiencePackageTier {
        .tier(forBudgetCeiling: budget.upperBound)
    }

    var request: ExperienceRequest {
        ExperienceRequest(category: category, budget: budget, dateTime: dateTime)
    }

    @MainActor
    func findMatches(for user: UserProfile) async -> CuratedMatchBatch? {
        isSearching = true
        defer { isSearching = false }
        return try? await MatchService.shared.curatedBatch(for: request, user: user)
    }
}

// MARK: - Curated Matches

@Observable
final class MatchQueueViewModel {
    let batch: CuratedMatchBatch
    private(set) var index = 0

    init(batch: CuratedMatchBatch) {
        self.batch = batch
    }

    var current: MatchCandidate? {
        batch.candidates.indices.contains(index) ? batch.candidates[index] : nil
    }

    var position: String { "\(index + 1) of \(batch.candidates.count)" }
    var hasMore: Bool { index + 1 < batch.candidates.count }

    func next() {
        guard hasMore else { return }
        index += 1
    }
}

// MARK: - Experience Hub

@Observable
final class HomeViewModel {
    var recommended: [Experience] = []

    func load(for user: UserProfile) {
        recommended = MatchService.shared.recommendations(for: user)
    }
}
