import SwiftUI

struct PostDateFeedbackView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var vm: FeedbackViewModel

    private let booking: DateBooking

    init(booking: DateBooking) {
        self.booking = booking
        _vm = State(initialValue: FeedbackViewModel(booking: booking))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                header

                ratingBlock(
                    title: "Rate your date",
                    subtitle: "\(booking.companion.firstName) · \(booking.companion.profession)",
                    rating: $vm.feedback.dateRating)

                ratingBlock(
                    title: "Rate the experience",
                    subtitle: "\(booking.experience.title) · \(booking.experience.venueName)",
                    rating: $vm.feedback.experienceRating)

                vibesBlock
                seeAgainBlock
            }
            .padding(20)
        }
        .t42Screen()
        .safeAreaInset(edge: .bottom) { submitButton }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("How was it?")
                .font(T42.display(30))
                .foregroundStyle(T42.textPrimary)
            Text("Two quick ratings — they sharpen every future match.")
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)
        }
        .padding(.top, 16)
    }

    private func ratingBlock(title: String, subtitle: String, rating: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).foregroundStyle(T42.textPrimary)
            Text(subtitle).font(.caption).foregroundStyle(T42.textSecondary)
            StarRatingView(rating: rating)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .t42Card(padding: 18)
    }

    private var vibesBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Vibes").font(.headline).foregroundStyle(T42.textPrimary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 10)],
                      alignment: .leading, spacing: 10) {
                ForEach(VibeTag.allCases) { vibe in
                    TagChip(label: vibe.rawValue,
                            isSelected: vm.feedback.vibes.contains(vibe)) {
                        vm.toggleVibe(vibe)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .t42Card(padding: 18)
    }

    private var seeAgainBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Would you see them again?")
                .font(.headline)
                .foregroundStyle(T42.textPrimary)
            HStack(spacing: 10) {
                ForEach(YesNoMaybe.allCases) { answer in
                    TagChip(label: answer.rawValue,
                            isSelected: vm.feedback.wouldSeeAgain == answer) {
                        vm.feedback.wouldSeeAgain = answer
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .t42Card(padding: 18)
    }

    private var submitButton: some View {
        Button("Submit Feedback") {
            vm.submit(consent: appState.consent)
            dismiss()
        }
        .buttonStyle(T42PrimaryButtonStyle())
        .disabled(!vm.canSubmit)
        .opacity(vm.canSubmit ? 1 : 0.4)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(T42.background.opacity(0.92))
    }
}
