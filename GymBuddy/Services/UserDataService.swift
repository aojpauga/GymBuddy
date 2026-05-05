import Foundation
import Combine

class UserDataService: ObservableObject {
    static let shared = UserDataService()

    @Published var oneRepMaxes: UserOneRepMaxes {
        didSet { save(oneRepMaxes, key: "one_rep_maxes") }
    }

    @Published var workoutLogs: [WorkoutLog] {
        didSet { save(workoutLogs, key: "workout_logs") }
    }

    @Published var activeProgramEnrollment: ProgramEnrollment? {
        didSet { save(activeProgramEnrollment, key: "active_enrollment") }
    }

    private init() {
        oneRepMaxes = load(key: "one_rep_maxes") ?? UserOneRepMaxes(lifts: [:])
        workoutLogs = load(key: "workout_logs") ?? []
        activeProgramEnrollment = load(key: "active_enrollment")
    }

    // MARK: - 1RM helpers

    func set1RM(_ kg: Double, for liftKey: String) {
        oneRepMaxes.lifts[liftKey] = kg
    }

    func resolvedWeight(for loadSpec: LoadSpec) -> Double? {
        oneRepMaxes.weight(for: loadSpec)
    }

    // MARK: - Log helpers

    func save(log: WorkoutLog) {
        if let idx = workoutLogs.firstIndex(where: { $0.id == log.id }) {
            workoutLogs[idx] = log
        } else {
            workoutLogs.insert(log, at: 0)
        }
    }

    func log(for dayId: String) -> WorkoutLog? {
        workoutLogs.first { $0.programDayId == dayId }
    }

    // MARK: - Persistence

    private func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load<T: Decodable>(key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - Program Enrollment

struct ProgramEnrollment: Codable {
    let programId: String
    let startDate: Date
    var currentWeekIndex: Int
    var currentDayIndex: Int
}
