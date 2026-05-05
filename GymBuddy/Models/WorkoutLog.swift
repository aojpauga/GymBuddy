import Foundation

struct WorkoutLog: Codable, Identifiable {
    let id: String
    let programId: String
    let programDayId: String
    let date: Date
    var durationSeconds: Int?
    var blockLogs: [BlockLog]
    var notes: String?

    var isComplete: Bool { durationSeconds != nil }
}

struct BlockLog: Codable, Identifiable {
    let id: String
    let blockId: String
    var exerciseLogs: [ExerciseLog]
}

struct ExerciseLog: Codable, Identifiable {
    let id: String
    let exerciseId: String
    let exerciseName: String
    var setLogs: [SetLog]
}

struct SetLog: Codable, Identifiable {
    let id: String
    let setNumber: Int
    var weightKg: Double?
    var reps: Int?
    var rpe: Double?
    var completed: Bool
    var isWarmup: Bool
}
