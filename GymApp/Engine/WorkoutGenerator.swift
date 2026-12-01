import Foundation

/// Everything the generator needs to build a routine.
struct GenerationRequest {
    var equipment: Set<Equipment>
    var minutes: Int
    var focuses: Set<TrainingFocus>
    var level: ExperienceLevel
}

/// A deterministic-but-varied, offline rule-based workout generator.
///
/// It filters the database to what the user can actually do, balances exercises
/// across the target muscle groups, and adds movements until the time budget is
/// filled.
struct WorkoutGenerator {
    let database: [Exercise]

    /// Minutes reserved for a general warm-up before the working sets.
    private let warmupMinutes = 5

    init(database: [Exercise] = ExerciseDatabase.all) {
        self.database = database
    }

    func generate(_ request: GenerationRequest) -> Workout {
        let equipment = request.equipment

        let targetMuscles = TrainingFocus.targetMuscles(for: request.focuses)
        let targetMuscleSet = Set(targetMuscles)
        let levelRank = request.level.rank

        let candidates = database.filter { exercise in
            Set(exercise.requiredEquipment).isSubset(of: equipment)
                && exercise.difficulty.rank <= levelRank
                && !Set(exercise.muscleGroups).isDisjoint(with: targetMuscleSet)
        }

        // Bucket candidates by each target muscle, hardest-appropriate first,
        // with light shuffling so "Regenerate" produces variety.
        var byMuscle: [MuscleGroup: [Exercise]] = [:]
        for muscle in targetMuscles {
            let list = candidates.filter { $0.muscleGroups.contains(muscle) }
            byMuscle[muscle] = list
                .shuffled()
                .sorted { $0.difficulty.rank > $1.difficulty.rank }
        }

        let sets = request.level.sets
        let rest = request.level.restSeconds

        var remainingBudget = max(0, request.minutes - warmupMinutes)
        var items: [WorkoutExercise] = []
        var usedIDs: Set<String> = []
        var cursor: [MuscleGroup: Int] = [:]

        // Round-robin across the target muscles for balanced coverage.
        var madeProgress = true
        while remainingBudget > 0 && madeProgress {
            madeProgress = false
            for muscle in targetMuscles {
                guard let list = byMuscle[muscle], !list.isEmpty else { continue }
                var index = cursor[muscle, default: 0]
                while index < list.count && usedIDs.contains(list[index].id) {
                    index += 1
                }
                cursor[muscle] = index + 1
                guard index < list.count else { continue }

                let exercise = list[index]
                let reps = reps(for: exercise, level: request.level)
                let cost = minutes(sets: sets, reps: reps, rest: rest, isTimed: exercise.isTimed)

                // Always allow at least one exercise.
                if cost <= remainingBudget || items.isEmpty {
                    items.append(WorkoutExercise(exercise: exercise, sets: sets, reps: reps, restSeconds: rest))
                    usedIDs.insert(exercise.id)
                    remainingBudget -= cost
                    madeProgress = true
                }

                if remainingBudget <= 0 { break }
            }
        }

        let workingMinutes = items.reduce(0) { total, item in
            total + minutes(sets: item.sets, reps: item.reps, rest: item.restSeconds, isTimed: item.exercise.isTimed)
        }
        let estimated = items.isEmpty ? 0 : warmupMinutes + workingMinutes

        return Workout(focuses: request.focuses, level: request.level, items: items, estimatedMinutes: estimated)
    }

    /// Whether another exercise can take this slot: same primary muscle, allowed
    /// equipment and level, and not already in the workout.
    func canReplace(_ item: WorkoutExercise, in workout: Workout, equipment: Set<Equipment>) -> Bool {
        !alternatives(for: item, in: workout, equipment: equipment).isEmpty
    }

    /// Replaces one exercise with a different one for the same muscle. The slot
    /// keeps its identity so the row stays put. Returns nil when nothing else fits.
    func swapping(_ itemID: UUID, in workout: Workout, equipment: Set<Equipment>) -> Workout? {
        guard let index = workout.items.firstIndex(where: { $0.id == itemID }) else { return nil }
        let item = workout.items[index]
        guard let exercise = alternatives(for: item, in: workout, equipment: equipment).randomElement() else {
            return nil
        }

        var items = workout.items
        items[index] = WorkoutExercise(
            id: item.id,
            exercise: exercise,
            sets: workout.level.sets,
            reps: reps(for: exercise, level: workout.level),
            restSeconds: workout.level.restSeconds
        )

        return Workout(
            id: workout.id,
            focuses: workout.focuses,
            level: workout.level,
            items: items,
            estimatedMinutes: estimatedMinutes(for: items)
        )
    }

    private func alternatives(for item: WorkoutExercise, in workout: Workout, equipment: Set<Equipment>) -> [Exercise] {
        let used = Set(workout.items.map(\.exercise.id))
        let targetMuscles = Set(TrainingFocus.targetMuscles(for: workout.focuses))
        let primary = item.primaryMuscle

        return database.filter { exercise in
            !used.contains(exercise.id)
                && Set(exercise.requiredEquipment).isSubset(of: equipment)
                && exercise.difficulty.rank <= workout.level.rank
                && exercise.muscleGroups.contains(primary)
                && !Set(exercise.muscleGroups).isDisjoint(with: targetMuscles)
        }
    }

    private func estimatedMinutes(for items: [WorkoutExercise]) -> Int {
        guard !items.isEmpty else { return 0 }
        let working = items.reduce(0) { total, item in
            total + minutes(sets: item.sets, reps: item.reps, rest: item.restSeconds, isTimed: item.exercise.isTimed)
        }
        return warmupMinutes + working
    }

    /// Reps scale with experience: beginners do more reps with lighter effort,
    /// advanced lifters do fewer heavier reps. Timed holds invert this (longer
    /// holds are harder).
    private func reps(for exercise: Exercise, level: ExperienceLevel) -> Int {
        if exercise.isTimed {
            switch level {
            case .beginner: return exercise.minReps
            case .intermediate: return (exercise.minReps + exercise.maxReps) / 2
            case .advanced: return exercise.maxReps
            }
        } else {
            switch level {
            case .beginner: return exercise.maxReps
            case .intermediate: return (exercise.minReps + exercise.maxReps) / 2
            case .advanced: return exercise.minReps
            }
        }
    }

    /// Rough time estimate for one exercise, in whole minutes.
    private func minutes(sets: Int, reps: Int, rest: Int, isTimed: Bool) -> Int {
        let workSecondsPerSet = isTimed ? Double(reps) : Double(reps) * 3.5
        let perSet = workSecondsPerSet + Double(rest)
        let transitionSeconds = 30.0
        let totalSeconds = Double(sets) * perSet + transitionSeconds
        return max(1, Int((totalSeconds / 60).rounded()))
    }
}
