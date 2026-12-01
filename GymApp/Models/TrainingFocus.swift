import Foundation

/// What the user wants to train in a given session.
enum TrainingFocus: String, CaseIterable, Identifiable, Codable {
    case fullBody
    case chest
    case back
    case shoulders
    case arms
    case legs
    case core

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fullBody: return "Full Body"
        default: return rawValue.capitalized
        }
    }

    /// The muscle groups this focus should draw exercises from.
    var targetMuscles: [MuscleGroup] {
        switch self {
        case .fullBody: return MuscleGroup.allCases
        case .chest: return [.chest]
        case .back: return [.back]
        case .shoulders: return [.shoulders]
        case .arms: return [.arms]
        case .legs: return [.legs]
        case .core: return [.core]
        }
    }

    /// The combined muscle groups for a set of selected focuses. Full Body covers
    /// everything; an empty selection covers nothing; otherwise it's the union of
    /// the picked groups, returned in a stable order.
    static func targetMuscles(for focuses: Set<TrainingFocus>) -> [MuscleGroup] {
        if focuses.contains(.fullBody) {
            return MuscleGroup.allCases
        }
        if focuses.isEmpty {
            return []
        }
        let selected = Set(focuses.flatMap { $0.targetMuscles })
        return MuscleGroup.allCases.filter { selected.contains($0) }
    }

    /// A short display label for a set of selected focuses (e.g. "Chest · Back").
    static func title(for focuses: Set<TrainingFocus>) -> String {
        if focuses.contains(.fullBody) {
            return TrainingFocus.fullBody.displayName
        }
        if focuses.isEmpty {
            return ""
        }
        return TrainingFocus.allCases
            .filter { focuses.contains($0) }
            .map { $0.displayName }
            .joined(separator: " · ")
    }
}
