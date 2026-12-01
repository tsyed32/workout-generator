import Foundation

/// A single exercise in the built-in database.
struct Exercise: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let muscleGroups: [MuscleGroup]
    /// All of these must be available for the exercise to be usable.
    let requiredEquipment: [Equipment]
    /// The minimum experience level appropriate for this movement.
    let difficulty: ExperienceLevel
    let howToTip: String
    /// Lower/upper bound of the recommended rep range (or seconds, when `isTimed`).
    let minReps: Int
    let maxReps: Int
    /// When true, `reps` represents a hold duration in seconds rather than repetitions.
    let isTimed: Bool

    init(
        id: String,
        name: String,
        muscleGroups: [MuscleGroup],
        requiredEquipment: [Equipment],
        difficulty: ExperienceLevel,
        howToTip: String,
        minReps: Int,
        maxReps: Int,
        isTimed: Bool = false
    ) {
        self.id = id
        self.name = name
        self.muscleGroups = muscleGroups
        self.requiredEquipment = requiredEquipment
        self.difficulty = difficulty
        self.howToTip = howToTip
        self.minReps = minReps
        self.maxReps = maxReps
        self.isTimed = isTimed
    }

    var primaryMuscle: MuscleGroup { muscleGroups.first ?? .core }
}
