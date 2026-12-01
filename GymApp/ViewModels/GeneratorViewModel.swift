import SwiftUI
import Observation

/// Holds the user's selections and produces workouts on demand.
@Observable
final class GeneratorViewModel {
    var selectedEquipment: Set<Equipment> = [.bodyweight]
    var minutes: Int = 30
    var selectedFocuses: Set<TrainingFocus> = [.fullBody]
    var level: ExperienceLevel = .beginner

    private let generator = WorkoutGenerator()

    func isSelected(_ equipment: Equipment) -> Bool {
        selectedEquipment.contains(equipment)
    }

    func toggle(_ equipment: Equipment) {
        if selectedEquipment.contains(equipment) {
            selectedEquipment.remove(equipment)
        } else {
            selectedEquipment.insert(equipment)
        }
    }

    func isSelected(_ focus: TrainingFocus) -> Bool {
        selectedFocuses.contains(focus)
    }

    /// Focus is multi-select. "Full Body" is mutually exclusive with the specific
    /// muscle groups: picking it clears the others, and picking a muscle group
    /// clears Full Body. Either list can be cleared completely.
    func toggle(_ focus: TrainingFocus) {
        if focus == .fullBody {
            if selectedFocuses.contains(.fullBody) {
                selectedFocuses.remove(.fullBody)
            } else {
                selectedFocuses = [.fullBody]
            }
            return
        }

        selectedFocuses.remove(.fullBody)
        if selectedFocuses.contains(focus) {
            selectedFocuses.remove(focus)
        } else {
            selectedFocuses.insert(focus)
        }
    }

    var canGenerate: Bool {
        !selectedEquipment.isEmpty && !selectedFocuses.isEmpty
    }

    func makeWorkout() -> Workout {
        generator.generate(
            GenerationRequest(
                equipment: selectedEquipment,
                minutes: minutes,
                focuses: selectedFocuses,
                level: level
            )
        )
    }

    func canReplace(_ item: WorkoutExercise, in workout: Workout) -> Bool {
        generator.canReplace(item, in: workout, equipment: selectedEquipment)
    }

    func swapping(_ itemID: UUID, in workout: Workout) -> Workout? {
        generator.swapping(itemID, in: workout, equipment: selectedEquipment)
    }
}
