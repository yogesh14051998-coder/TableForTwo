import Foundation
import Observation

@Observable
final class OnboardingViewModel {

    enum Step: Int, CaseIterable {
        case welcome, identity, preferences, interests
    }

    var step: Step = .welcome

    var firstName = ""
    var age = 28
    var gender: Gender = .woman
    var interestedIn: Set<Gender> = []
    var minAge: Double = 25
    var maxAge: Double = 38
    var city = "Los Angeles, CA"
    var profession = ""
    var interests: Set<InterestTag> = []

    var progress: Double {
        Double(step.rawValue + 1) / Double(Step.allCases.count)
    }

    var canContinue: Bool {
        switch step {
        case .welcome: true
        case .identity: !firstName.trimmingCharacters(in: .whitespaces).isEmpty && !interestedIn.isEmpty
        case .preferences: !city.trimmingCharacters(in: .whitespaces).isEmpty
        case .interests: (1...InterestTag.selectionLimit).contains(interests.count)
        }
    }

    func toggleInterestedIn(_ gender: Gender) {
        if interestedIn.contains(gender) { interestedIn.remove(gender) }
        else { interestedIn.insert(gender) }
    }

    func toggleInterest(_ tag: InterestTag) {
        if interests.contains(tag) {
            interests.remove(tag)
        } else if interests.count < InterestTag.selectionLimit {
            interests.insert(tag)
        }
    }

    func advance(into appState: AppState) {
        guard let next = Step(rawValue: step.rawValue + 1) else {
            finish(into: appState)
            return
        }
        step = next
    }

    func back() {
        if let previous = Step(rawValue: step.rawValue - 1) { step = previous }
    }

    private func finish(into appState: AppState) {
        appState.currentUser = UserProfile(
            firstName: firstName,
            age: age,
            gender: gender,
            interestedIn: interestedIn,
            preferredAgeRange: Int(minAge)...Int(maxAge),
            city: city,
            profession: profession.isEmpty ? "—" : profession,
            bio: "",
            interests: Array(interests),
            trustedContact: nil)
        appState.hasCompletedOnboarding = true
        AnalyticsService.shared.track("onboarding_completed", consent: appState.consent)
    }
}
