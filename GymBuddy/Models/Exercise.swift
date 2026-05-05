import Foundation
import SwiftUI

struct Exercise: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var primaryMuscles: [MuscleGroup]
    var secondaryMuscles: [MuscleGroup]
    var equipment: Equipment
    var difficulty: Difficulty
    var category: ExerciseCategory
    var instructions: String
    var tips: [String]
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, back, shoulders, biceps, triceps
    case quads, hamstrings, glutes, calves
    case core, forearms, traps

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: return "Chest"
        case .back: return "Back"
        case .shoulders: return "Shoulders"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .quads: return "Quads"
        case .hamstrings: return "Hamstrings"
        case .glutes: return "Glutes"
        case .calves: return "Calves"
        case .core: return "Core"
        case .forearms: return "Forearms"
        case .traps: return "Traps"
        }
    }

    var color: Color {
        switch self {
        case .chest: return .red
        case .back: return .blue
        case .shoulders: return .orange
        case .biceps: return .purple
        case .triceps: return .indigo
        case .quads: return .green
        case .hamstrings: return .teal
        case .glutes: return .pink
        case .calves: return .mint
        case .core: return .yellow
        case .forearms: return .brown
        case .traps: return .cyan
        }
    }

    var splitCategory: SplitCategory {
        switch self {
        case .chest, .shoulders, .triceps: return .push
        case .back, .biceps, .traps, .forearms: return .pull
        case .quads, .hamstrings, .glutes, .calves: return .legs
        case .core: return .core
        }
    }
}

enum SplitCategory: String, CaseIterable, Identifiable {
    case push = "Push"
    case pull = "Pull"
    case legs = "Legs"
    case core = "Core"

    var id: String { rawValue }

    var muscles: [MuscleGroup] {
        switch self {
        case .push: return [.chest, .shoulders, .triceps]
        case .pull: return [.back, .biceps, .traps, .forearms]
        case .legs: return [.quads, .hamstrings, .glutes, .calves]
        case .core: return [.core]
        }
    }

    var icon: String {
        switch self {
        case .push: return "arrow.up.circle"
        case .pull: return "arrow.down.circle"
        case .legs: return "figure.walk"
        case .core: return "scope"
        }
    }
}

enum Equipment: String, Codable, CaseIterable, Identifiable {
    case barbell, dumbbell, cable, machine, bodyweight, kettlebell, band, ezBar

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .barbell: return "Barbell"
        case .dumbbell: return "Dumbbell"
        case .cable: return "Cable"
        case .machine: return "Machine"
        case .bodyweight: return "Bodyweight"
        case .kettlebell: return "Kettlebell"
        case .band: return "Band"
        case .ezBar: return "EZ Bar"
        }
    }

    var icon: String {
        switch self {
        case .barbell: return "dumbbell"
        case .dumbbell: return "dumbbell"
        case .cable: return "cable.connector"
        case .machine: return "gearshape"
        case .bodyweight: return "figure.strengthtraining.traditional"
        case .kettlebell: return "dumbbell"
        case .band: return "oval"
        case .ezBar: return "dumbbell"
        }
    }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

enum ExerciseCategory: String, Codable, CaseIterable, Identifiable {
    case compound, isolation

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}
