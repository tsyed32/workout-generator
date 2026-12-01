import Foundation

/// A prescribed exercise within a generated workout.
struct WorkoutExercise: Identifiable, Hashable {
    let id: UUID
    let exercise: Exercise
    let sets: Int
    let reps: Int
    let restSeconds: Int

    init(
        id: UUID = UUID(),
        exercise: Exercise,
        sets: Int,
        reps: Int,
        restSeconds: Int
    ) {
        self.id = id
        self.exercise = exercise
        self.sets = sets
        self.reps = reps
        self.restSeconds = restSeconds
    }

    var primaryMuscle: MuscleGroup { exercise.primaryMuscle }

    /// e.g. "3 × 12 reps" or "3 × 45 sec"
    var prescription: String {
        if exercise.isTimed {
            return "\(sets) × \(reps) sec"
        }
        return "\(sets) × \(reps) reps"
    }
}

/// The full result of the generator.
struct Workout: Identifiable, Hashable {
    let id: UUID
    let focuses: Set<TrainingFocus>
    let level: ExperienceLevel
    let items: [WorkoutExercise]
    let estimatedMinutes: Int

    init(
        id: UUID = UUID(),
        focuses: Set<TrainingFocus>,
        level: ExperienceLevel,
        items: [WorkoutExercise],
        estimatedMinutes: Int
    ) {
        self.id = id
        self.focuses = focuses
        self.level = level
        self.items = items
        self.estimatedMinutes = estimatedMinutes
    }

    /// A short display label for the chosen focuses (e.g. "Chest · Back").
    var focusTitle: String { TrainingFocus.title(for: focuses) }

    static func == (lhs: Workout, rhs: Workout) -> Bool {
        lhs.id == rhs.id && lhs.items == rhs.items && lhs.estimatedMinutes == rhs.estimatedMinutes
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(items)
        hasher.combine(estimatedMinutes)
    }
}
