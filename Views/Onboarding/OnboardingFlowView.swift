import SwiftUI

struct OnboardingFlowView: View {
    @Environment(AppState.self) private var appState
    @State private var vm = OnboardingViewModel()

    var body: some View {
        VStack(spacing: 24) {
            progressBar

            ScrollView {
                Group {
                    switch vm.step {
                    case .welcome: welcome
                    case .identity: identity
                    case .preferences: preferences
                    case .interests: interestsStep
                    }
                }
                .padding(24)
            }

            footer
        }
        .t42Screen()
        .animation(.snappy, value: vm.step)
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(T42.surfaceRaised)
                Capsule().fill(T42.goldGradient)
                    .frame(width: proxy.size.width * vm.progress)
            }
        }
        .frame(height: 4)
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private var welcome: some View {
        VStack(spacing: 18) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(T42.goldGradient)
                .padding(.top, 48)
            Text("Table for 2")
                .font(T42.display(40))
                .foregroundStyle(T42.textPrimary)
            Text("From match to memory.\nPick the experience first — we'll curate who joins you.")
                .font(.body)
                .foregroundStyle(T42.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 22) {
            SectionHeader(title: "About you")

            labeledField("First name") {
                TextField("Your name", text: $vm.firstName)
                    .textFieldStyle(.plain)
            }

            labeledField("Age — \(vm.age)") {
                Slider(value: Binding(
                    get: { Double(vm.age) },
                    set: { vm.age = Int($0) }), in: 18...80, step: 1)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("I am").font(.subheadline).foregroundStyle(T42.textSecondary)
                HStack {
                    ForEach(Gender.allCases) { g in
                        TagChip(label: g.rawValue, isSelected: vm.gender == g) {
                            vm.gender = g
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Interested in").font(.subheadline).foregroundStyle(T42.textSecondary)
                HStack {
                    ForEach(Gender.allCases) { g in
                        TagChip(label: g.rawValue, isSelected: vm.interestedIn.contains(g)) {
                            vm.toggleInterestedIn(g)
                        }
                    }
                }
            }
        }
    }

    private var preferences: some View {
        VStack(alignment: .leading, spacing: 22) {
            SectionHeader(title: "Preferences")

            labeledField("Location") {
                TextField("City, State", text: $vm.city)
                    .textFieldStyle(.plain)
            }

            labeledField("Profession (optional)") {
                TextField("What do you do?", text: $vm.profession)
                    .textFieldStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Age range — \(Int(vm.minAge)) to \(Int(vm.maxAge))")
                    .font(.subheadline).foregroundStyle(T42.textSecondary)
                Slider(value: $vm.minAge, in: 18...60, step: 1) {
                } minimumValueLabel: { Text("18").font(.caption2) } maximumValueLabel: { Text("60").font(.caption2) }
                Slider(value: $vm.maxAge, in: vm.minAge...80, step: 1) {
                } minimumValueLabel: { Text("Min").font(.caption2) } maximumValueLabel: { Text("80").font(.caption2) }
            }
            .foregroundStyle(T42.textSecondary)
        }
    }

    private var interestsStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Your interests")
            Text("Select up to \(InterestTag.selectionLimit) — \(vm.interests.count) of \(InterestTag.selectionLimit) chosen")
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)],
                      alignment: .leading, spacing: 10) {
                ForEach(InterestTag.allCases) { tag in
                    TagChip(label: tag.rawValue, isSelected: vm.interests.contains(tag)) {
                        vm.toggleInterest(tag)
                    }
                }
            }
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            if vm.step != .welcome {
                Button("Back") { vm.back() }
                    .buttonStyle(T42GhostButtonStyle())
                    .frame(width: 110)
            }
            Button(vm.step == .interests ? "Take a Seat" : "Continue") {
                vm.advance(into: appState)
            }
            .buttonStyle(T42PrimaryButtonStyle())
            .disabled(!vm.canContinue)
            .opacity(vm.canContinue ? 1 : 0.4)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }

    private func labeledField(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.subheadline).foregroundStyle(T42.textSecondary)
            content()
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(T42.surfaceRaised))
                .foregroundStyle(T42.textPrimary)
        }
    }
}
