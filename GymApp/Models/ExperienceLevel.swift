import Foundation

/// How experienced the user is. Drives sets, reps, rest, and exercise difficulty.
enum ExperienceLevel: String, CaseIterable, Identifiable, Codable {
    case beginner
    case intermediate
    case advanced

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    /// Ordering used to compare difficulty tiers (beginner < intermediate < advanced).
    var rank: Int {
        switch self {
        case .beginner: return 0
        case .intermediate: return 1
        case .advanced: return 2
        }
    }

    /// Number of working sets per exercise.
    var sets: Int {
        switch self {
        case .beginner: return 3
        case .intermediate: return 4
        case .advanced: return 4
        }
    }

    /// Rest between sets, in seconds.
    var restSeconds: Int {
        switch self {
        case .beginner: return 60
        case .intermediate: return 75
        case .advanced: return 90
        }
    }

    var subtitle: String {
        switch self {
        case .beginner: return "New to the gym"
        case .intermediate: return "Trained for a while"
        case .advanced: return "Experienced lifter"
        }
    }
}
