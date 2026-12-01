import Foundation

/// A piece of equipment a user might have available at their gym.
enum Equipment: String, CaseIterable, Identifiable, Codable {
    case bodyweight
    case dumbbell
    case barbell
    case bench
    case machine
    case cable
    case kettlebell
    case pullUpBar
    case resistanceBand

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bodyweight: return "Bodyweight"
        case .dumbbell: return "Dumbbells"
        case .barbell: return "Barbell"
        case .bench: return "Bench"
        case .machine: return "Machines"
        case .cable: return "Cables"
        case .kettlebell: return "Kettlebell"
        case .pullUpBar: return "Pull-Up Bar"
        case .resistanceBand: return "Resistance Bands"
        }
    }

    var systemImage: String {
        switch self {
        case .bodyweight: return "figure.strengthtraining.functional"
        case .dumbbell: return "dumbbell.fill"
        case .barbell: return "figure.strengthtraining.traditional"
        case .bench: return "chair.lounge.fill"
        case .machine: return "gearshape.2.fill"
        case .cable: return "cable.connector"
        case .kettlebell: return "figure.cross.training"
        case .pullUpBar: return "figure.play"
        case .resistanceBand: return "line.diagonal"
        }
    }

    /// Name of a custom asset-catalog icon to use instead of an SF Symbol, when set.
    var customIconName: String? {
        switch self {
        case .bench: return "bench"
        case .cable: return "cable"
        case .kettlebell: return "kettlebell"
        default: return nil
        }
    }
}
