import SwiftUI

/// Displays a generated workout with a header summary and per-exercise cards.
struct WorkoutView: View {
    @State private var workout: Workout
    @State private var completedIDs: Set<UUID> = []

    private let regenerate: () -> Workout
    private let canReplace: (WorkoutExercise, Workout) -> Bool
    private let swap: (UUID, Workout) -> Workout?

    private var completedCount: Int {
        workout.items.filter { completedIDs.contains($0.id) }.count
    }

    init(
        workout: Workout,
        regenerate: @escaping () -> Workout,
        canReplace: @escaping (WorkoutExercise, Workout) -> Bool = { _, _ in false },
        swap: @escaping (UUID, Workout) -> Workout? = { _, _ in nil }
    ) {
        _workout = State(initialValue: workout)
        self.regenerate = regenerate
        self.canReplace = canReplace
        self.swap = swap
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                summaryHeader
                if workout.items.isEmpty {
                    emptyState
                } else {
                    ForEach(Array(workout.items.enumerated()), id: \.element.id) { index, item in
                        WorkoutExerciseCard(
                            index: index + 1,
                            item: item,
                            isCompleted: completedIDs.contains(item.id),
                            canSwap: canReplace(item, workout),
                            onToggleCompleted: { toggleCompleted(item.id) },
                            onSwap: { swapExercise(item.id) }
                        )
                    }
                }
                actionButtons
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Your Workout")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var summaryHeader: some View {
        VStack(spacing: 12) {
            Text(workout.focusTitle.uppercased())
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .foregroundStyle(.white.opacity(0.9))
            HStack(spacing: 28) {
                stat(value: "\(workout.estimatedMinutes)", unit: "min")
                stat(value: "\(workout.items.count)", unit: workout.items.count == 1 ? "exercise" : "exercises")
                stat(value: workout.level.displayName, unit: "level")
            }
            if !workout.items.isEmpty {
                Text("\(completedCount) of \(workout.items.count) done")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.95))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.accentColor, Color.accentColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }

    private func stat(value: String, unit: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
            Text(unit)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "dumbbell")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("No matching exercises")
                .font(.headline)
            Text("Try selecting more equipment or increasing your available time, then regenerate.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private var actionButtons: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                workout = regenerate()
                completedIDs = []
            }
        } label: {
            Label("Regenerate", systemImage: "arrow.triangle.2.circlepath")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.bordered)
        .padding(.top, 4)
    }

    private func swapExercise(_ id: UUID) {
        guard let updated = swap(id, workout) else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            completedIDs.remove(id)
            workout = updated
        }
    }

    private func toggleCompleted(_ id: UUID) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if completedIDs.contains(id) {
                completedIDs.remove(id)
            } else {
                completedIDs.insert(id)
            }
        }
    }
}

#Preview {
    NavigationStack {
        WorkoutView(
            workout: WorkoutGenerator().generate(
                GenerationRequest(equipment: [.bodyweight, .dumbbell], minutes: 40, focuses: [.fullBody], level: .beginner)
            )
        ) {
            WorkoutGenerator().generate(
                GenerationRequest(equipment: [.bodyweight, .dumbbell], minutes: 40, focuses: [.fullBody], level: .beginner)
            )
        }
    }
}
