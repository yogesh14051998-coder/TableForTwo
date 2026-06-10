import SwiftUI

struct ExperienceSelectionView: View {
    @Environment(AppState.self) private var appState
    @State private var vm: ExperienceSelectionViewModel
    @State private var batch: CuratedMatchBatch?

    init(preselect: ExperienceCategory? = nil) {
        let model = ExperienceSelectionViewModel()
        if let preselect { model.category = preselect }
        _vm = State(initialValue: model)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                categoryGrid
                budgetSection
                dateTimeSection
                tierCallout
            }
            .padding(20)
            .padding(.bottom, 12)
        }
        .t42Screen()
        .safeAreaInset(edge: .bottom) { findMatchesButton }
        .navigationTitle("Choose the Experience")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $batch) { batch in
            CuratedMatchView(batch: batch)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Date first. Swipe never.")
                .font(T42.display(28))
                .foregroundStyle(T42.textPrimary)
            Text("Pick the experience and we'll curate who joins you at the table.")
                .font(.subheadline)
                .foregroundStyle(T42.textSecondary)
        }
    }

    private var categoryGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Experience")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())],
                      spacing: 12) {
                ForEach(ExperienceCategory.allCases) { category in
                    CategoryCard(category: category, isSelected: vm.category == category) {
                        withAnimation(.snappy) { vm.category = category }
                    }
                }
            }
        }
    }

    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Budget for two")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ExperienceSelectionViewModel.budgetPresets, id: \.self) { range in
                        TagChip(
                            label: ExperienceSelectionViewModel.label(for: range),
                            systemImage: "dollarsign.circle",
                            isSelected: vm.budget == range) {
                                withAnimation(.snappy) { vm.budget = range }
                            }
                    }
                }
            }
        }
    }

    private var dateTimeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Date & time")
            DatePicker(
                "When",
                selection: $vm.dateTime,
                in: Date.now...,
                displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.compact)
                .foregroundStyle(T42.textPrimary)
                .tint(T42.gold)
                .t42Card()
        }
    }

    private var tierCallout: some View {
        HStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .foregroundStyle(T42.goldGradient)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(vm.packageTier.rawValue) package")
                    .font(.headline)
                    .foregroundStyle(T42.textPrimary)
                Text("Curated venues in the \(vm.packageTier.displayRange) range")
                    .font(.caption)
                    .foregroundStyle(T42.textSecondary)
            }
            Spacer()
            TierBadge(tier: vm.packageTier)
        }
        .t42Card()
    }

    private var findMatchesButton: some View {
        Button {
            Task {
                batch = await vm.findMatches(for: appState.currentUser)
            }
        } label: {
            HStack(spacing: 8) {
                if vm.isSearching {
                    ProgressView().tint(T42.onGold)
                    Text("Curating...")
                } else {
                    Image(systemName: "sparkles")
                    Text("Curate My 3 Matches")
                }
            }
        }
        .buttonStyle(T42PrimaryButtonStyle())
        .disabled(vm.isSearching)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(T42.background.opacity(0.92))
    }
}

private struct CategoryCard: View {
    let category: ExperienceCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundStyle(isSelected ? AnyShapeStyle(T42.goldGradient) : AnyShapeStyle(T42.purple))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(T42.surfaceRaised))
                Text(category.rawValue)
                    .font(.headline)
                    .foregroundStyle(T42.textPrimary)
                Text(category.tagline)
                    .font(.caption2)
                    .foregroundStyle(T42.textSecondary)
                    .lineLimit(2, reservesSpace: true)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected ? T42.surfaceRaised : T42.surface))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isSelected ? T42.gold : T42.stroke, lineWidth: isSelected ? 1.5 : 1))
        }
        .buttonStyle(.plain)
    }
}
