import SwiftUI

/// Shared exercise card used in plan views.
struct WorkoutExerciseCard: View {
    let index: Int
    let item: WorkoutExercise
    let isCompleted: Bool
    let canSwap: Bool
    let onToggleCompleted: () -> Void
    let onSwap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                indexBadge
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.exercise.name)
                        .font(.headline)
                    muscleTag
                }
                Spacer()
            }

            HStack(spacing: 10) {
                metric(icon: "repeat", text: item.prescription)
                metric(icon: "timer", text: "Rest \(item.restSeconds)s")
            }

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.caption)
                    .foregroundStyle(.yellow)
                    .padding(.top, 2)
                Text(item.exercise.howToTip)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 10) {
                swapButton
                doneButton
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }

    private var indexBadge: some View {
        Group {
            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.headline)
            } else {
                Text("\(index)")
                    .font(.headline)
            }
        }
        .foregroundStyle(.white)
        .frame(width: 30, height: 30)
        .background(Circle().fill(isCompleted ? Color.green : Color.accentColor))
    }

    private var swapButton: some View {
        Button(action: onSwap) {
            Label("Swap", systemImage: "arrow.triangle.2.circlepath")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .foregroundStyle(canSwap ? Color.primary : Color.secondary)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(.tertiarySystemGroupedBackground))
                )
        }
        .buttonStyle(.plain)
        .disabled(!canSwap)
        .opacity(canSwap ? 1 : 0.45)
        .accessibilityLabel("Swap \(item.exercise.name) for another exercise")
    }

    private var doneButton: some View {
        Button(action: onToggleCompleted) {
            Label(
                isCompleted ? "Done" : "Mark done",
                systemImage: isCompleted ? "checkmark.circle.fill" : "checkmark.circle"
            )
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .foregroundStyle(isCompleted ? .white : Color.accentColor)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isCompleted ? Color.green : Color.accentColor.opacity(0.12))
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isCompleted ? "Mark \(item.exercise.name) not done" : "Mark \(item.exercise.name) done")
    }

    private var muscleTag: some View {
        Text(item.primaryMuscle.displayName)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(
                Capsule().fill(Color.accentColor.opacity(0.15))
            )
            .foregroundStyle(Color.accentColor)
    }

    private func metric(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(.tertiarySystemGroupedBackground))
        )
    }
}
