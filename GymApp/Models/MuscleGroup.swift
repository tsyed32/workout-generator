import Foundation

/// The major muscle groups the app trains.
enum MuscleGroup: String, CaseIterable, Identifiable, Codable {
    case chest
    case back
    case shoulders
    case arms
    case legs
    case core

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var systemImage: String {
        switch self {
        case .chest: return "figure.arms.open"
        case .back: return "figure.stand"
        case .shoulders: return "figure.boxing"
        case .arms: return "figure.strengthtraining.functional"
        case .legs: return "figure.walk"
        case .core: return "figure.core.training"
        }
    }
}
