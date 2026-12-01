import SwiftUI

/// The main input screen: pick equipment, time, focus, and experience level.
struct SetupView: View {
    @State private var viewModel = GeneratorViewModel()
    @State private var generatedWorkout: Workout?

    private let equipmentColumns = [GridItem(.adaptive(minimum: 104), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    equipmentSection
                    timeSection
                    focusSection
                    levelSection
                }
                .padding(20)
                .padding(.bottom, 90)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Build Workout")
            .safeAreaInset(edge: .bottom) {
                generateSection
            }
            .navigationDestination(item: $generatedWorkout) { workout in
                WorkoutView(
                    workout: workout,
                    regenerate: { viewModel.makeWorkout() },
                    canReplace: { viewModel.canReplace($0, in: $1) },
                    swap: { viewModel.swapping($0, in: $1) }
                )
            }
        }
    }

    // MARK: - Equipment

    private var equipmentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Available Equipment", subtitle: "Tap everything you have access to")
            LazyVGrid(columns: equipmentColumns, spacing: 12) {
                ForEach(Equipment.allCases) { equipment in
                    EquipmentChip(
                        equipment: equipment,
                        isSelected: viewModel.isSelected(equipment)
                    ) {
                        viewModel.toggle(equipment)
                    }
                }
            }
        }
    }

    // MARK: - Time

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Time Available", subtitle: "How long do you have today?")
            HStack {
                Text("\(viewModel.minutes) min")
                    .font(.title2.weight(.bold))
                    .monospacedDigit()
                Spacer()
                Stepper("", value: $viewModel.minutes, in: 10...120, step: 5)
                    .labelsHidden()
            }
            Slider(
                value: Binding(
                    get: { Double(viewModel.minutes) },
                    set: { viewModel.minutes = Int($0) }
                ),
                in: 10...120,
                step: 5
            )
            .tint(.accentColor)
        }
        .padding(16)
        .background(cardBackground)
    }

    // MARK: - Focus

    private var focusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Training Focus", subtitle: "Pick one or more")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                ForEach(TrainingFocus.allCases) { focus in
                    SelectablePill(
                        title: focus.displayName,
                        isSelected: viewModel.isSelected(focus)
                    ) {
                        viewModel.toggle(focus)
                    }
                }
            }
        }
    }

    // MARK: - Level

    private var levelSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Experience Level", subtitle: nil)
            VStack(spacing: 10) {
                ForEach(ExperienceLevel.allCases) { level in
                    LevelRow(
                        level: level,
                        isSelected: viewModel.level == level
                    ) {
                        viewModel.level = level
                    }
                }
            }
        }
    }

    // MARK: - Generate

    private var generateSection: some View {
        Button {
            generatedWorkout = viewModel.makeWorkout()
        } label: {
            Text("Generate Workout")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .buttonStyle(.borderedProminent)
        .disabled(!viewModel.canGenerate)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    // MARK: - Shared pieces

    private func sectionHeader(_ title: String, subtitle: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color(.secondarySystemGroupedBackground))
    }
}

// MARK: - Equipment chip

private struct EquipmentChip: View {
    let equipment: Equipment
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                icon
                    .frame(height: 26)
                Text(equipment.displayName)
                    .font(.footnote.weight(.medium))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 84)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? Color.accentColor : Color.primary)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.15) : Color(.secondarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var icon: some View {
        if let assetName = equipment.customIconName {
            Image(assetName)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
        } else {
            Image(systemName: equipment.systemImage)
                .font(.title2)
        }
    }
}

// MARK: - Selectable pill

private struct SelectablePill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(isSelected ? .white : .primary)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Level row

private struct LevelRow: View {
    let level: ExperienceLevel
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.displayName)
                        .font(.body.weight(.semibold))
                    Text(level.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SetupView()
}
