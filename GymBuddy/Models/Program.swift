import Foundation

// MARK: - Top Level

struct PrebuiltProgram: Codable, Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let goal: ProgramGoal
    let durationWeeks: Int
    let daysPerWeek: Int
    let difficulty: Difficulty
    let description: String
    let weeks: [ProgramWeek]
    let warmupLibrary: [String: WarmupRoutine]
    let mobilityLibrary: [String: MobilityRoutine]
}

enum ProgramGoal: String, Codable {
    case lean, bulk, strength, endurance
    var displayName: String {
        switch self {
        case .lean: return "Lean"
        case .bulk: return "Bulk"
        case .strength: return "Strength"
        case .endurance: return "Endurance"
        }
    }
}

// MARK: - Week / Day

struct ProgramWeek: Codable, Identifiable {
    let id: String
    let weekNumber: Int
    let label: String
    let isDeload: Bool
    let days: [ProgramDay]
}

struct ProgramDay: Codable, Identifiable {
    let id: String
    let dayNumber: Int
    let title: String
    let focus: String
    let warmupId: String?
    let mobilityId: String?
    let blocks: [WorkoutBlock]
}

// MARK: - Workout Blocks

struct WorkoutBlock: Codable, Identifiable {
    let id: String
    let type: BlockType
    let label: String?
    // For max_lift, superset, giant_set, circuit, fascial_pump, drop_set, single
    let exercises: [ProgramExercise]?
    // For directive (text instructions) or cardio
    let directive: String?
    let cardio: CardioSpec?
}

enum BlockType: String, Codable {
    case maxLift = "max_lift"
    case superset
    case giantSet = "giant_set"
    case circuit
    case fascialPump = "fascial_pump"
    case dropSet = "drop_set"
    case single
    case directive
    case cardio
}

// MARK: - Exercise within a Program

struct ProgramExercise: Codable, Identifiable {
    let id: String
    let exerciseId: String          // References Exercise.id from the library
    let exerciseName: String        // Denormalized for display without lookup
    let sets: [SetSpec]
    let notes: String?
    let perSide: Bool?              // true = perform each side separately
    let onerm: String?              // e.g. "bench_press" — key into user's 1RM store
}

// MARK: - Set Specification

struct SetSpec: Codable, Identifiable {
    let id: String
    let setNumber: Int
    let reps: RepsSpec
    let load: LoadSpec?
    let rest: Int?                  // seconds
    let tempo: String?              // e.g. "3-1-1"
    let isWarmup: Bool?
}

enum RepsSpec: Codable {
    case fixed(Int)
    case range(min: Int, max: Int)
    case amrap
    case time(seconds: Int)
    case distance(metres: Int)

    enum CodingKeys: String, CodingKey { case type, value, min, max }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let type = try c.decode(String.self, forKey: .type)
        switch type {
        case "fixed":   self = .fixed(try c.decode(Int.self, forKey: .value))
        case "range":   self = .range(min: try c.decode(Int.self, forKey: .min),
                                      max: try c.decode(Int.self, forKey: .max))
        case "amrap":   self = .amrap
        case "time":    self = .time(seconds: try c.decode(Int.self, forKey: .value))
        case "distance":self = .distance(metres: try c.decode(Int.self, forKey: .value))
        default:        self = .amrap
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .fixed(let n):
            try c.encode("fixed", forKey: .type); try c.encode(n, forKey: .value)
        case .range(let lo, let hi):
            try c.encode("range", forKey: .type)
            try c.encode(lo, forKey: .min); try c.encode(hi, forKey: .max)
        case .amrap:
            try c.encode("amrap", forKey: .type)
        case .time(let s):
            try c.encode("time", forKey: .type); try c.encode(s, forKey: .value)
        case .distance(let m):
            try c.encode("distance", forKey: .type); try c.encode(m, forKey: .value)
        }
    }

    var displayString: String {
        switch self {
        case .fixed(let n): return "\(n)"
        case .range(let lo, let hi): return "\(lo)–\(hi)"
        case .amrap: return "AMRAP"
        case .time(let s): return s >= 60 ? "\(s/60)min" : "\(s)s"
        case .distance(let m): return "\(m)m"
        }
    }
}

struct LoadSpec: Codable {
    let type: LoadType
    let percentage: Double?         // e.g. 0.75 = 75% of 1RM
    let onermKey: String?           // which lift's 1RM to base off
    let rpe: Double?                // RPE target (e.g. 8.0)
    let fixedKg: Double?            // absolute weight
    let note: String?               // e.g. "light", "moderate"

    var displayString: String {
        if let pct = percentage, let key = onermKey {
            return "\(Int(pct * 100))% \(key.replacingOccurrences(of: "_", with: " "))"
        }
        if let rpe = rpe { return "RPE \(Int(rpe))" }
        if let kg = fixedKg { return "\(kg)kg" }
        if let note = note { return note }
        return ""
    }
}

enum LoadType: String, Codable {
    case percentage1rm = "percentage_1rm"
    case rpe
    case fixed
    case bodyweight
    case note
}

// MARK: - Cardio

struct CardioSpec: Codable {
    let modality: String            // "LISS", "HIIT", "run", "bike"
    let durationMinutes: Int?
    let distanceKm: Double?
    let intervals: [CardioInterval]?
    let notes: String?
}

struct CardioInterval: Codable, Identifiable {
    let id: String
    let workSeconds: Int
    let restSeconds: Int
    let rounds: Int
}

// MARK: - Warmup & Mobility Routines

struct WarmupRoutine: Codable, Identifiable {
    let id: String
    let name: String
    let exercises: [RoutineItem]
}

struct MobilityRoutine: Codable, Identifiable {
    let id: String
    let name: String
    let exercises: [RoutineItem]
}

struct RoutineItem: Codable, Identifiable {
    let id: String
    let name: String
    let reps: RepsSpec?
    let sets: Int?
    let notes: String?
    let perSide: Bool?
}

// MARK: - User 1RM Store

struct UserOneRepMaxes: Codable {
    var lifts: [String: Double]     // key = lift id, value = kg

    subscript(key: String) -> Double? {
        get { lifts[key] }
        set { lifts[key] = newValue }
    }

    func weight(for loadSpec: LoadSpec) -> Double? {
        guard loadSpec.type == .percentage1rm,
              let pct = loadSpec.percentage,
              let key = loadSpec.onermKey,
              let max = lifts[key] else { return nil }
        return (max * pct).rounded(.toNearestOrEven)
    }
}
