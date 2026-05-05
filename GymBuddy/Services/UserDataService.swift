import Foundation
import Combine

class UserDataService: ObservableObject {
    static let shared = UserDataService()

    @Published var oneRepMaxes: UserOneRepMaxes {
        didSet { save(oneRepMaxes, key: "one_rep_maxes") }
    }

    @Published var oneRMHistory: [OneRMRecord] {
        didSet { save(oneRMHistory, key: "onerm_history") }
    }

    @Published var workoutLogs: [WorkoutLog] {
        didSet { save(workoutLogs, key: "workout_logs") }
    }

    @Published var activeProgramEnrollment: ProgramEnrollment? {
        didSet { save(activeProgramEnrollment, key: "active_enrollment") }
    }

    private init() {
        oneRepMaxes = load(key: "one_rep_maxes") ?? UserOneRepMaxes(lifts: [:])
        oneRMHistory = load(key: "onerm_history") ?? []
        workoutLogs = load(key: "workout_logs") ?? []
        activeProgramEnrollment = load(key: "active_enrollment")
    }

    // MARK: - 1RM

    func set1RM(_ kg: Double, for liftKey: String) {
        oneRepMaxes.lifts[liftKey] = kg
        let record = OneRMRecord(id: UUID().uuidString, liftKey: liftKey, weightKg: kg, date: Date())
        oneRMHistory.append(record)
    }

    func resolvedWeight(for loadSpec: LoadSpec) -> Double? {
        oneRepMaxes.weight(for: loadSpec)
    }

    func history(for liftKey: String) -> [OneRMRecord] {
        oneRMHistory.filter { $0.liftKey == liftKey }.sorted { $0.date < $1.date }
    }

    // MARK: - Logs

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

    // MARK: - Enrollment

    func enroll(in program: PrebuiltProgram) {
        activeProgramEnrollment = ProgramEnrollment(
            programId: program.id,
            startDate: Date(),
            currentWeekIndex: 0,
            currentDayIndex: 0
        )
    }

    func advanceEnrollment() {
        guard var enrollment = activeProgramEnrollment,
              let program = ProgramService.shared.program(id: enrollment.programId) else { return }
        let week = program.weeks[safe: enrollment.currentWeekIndex]
        if let week, enrollment.currentDayIndex + 1 < week.days.count {
            enrollment.currentDayIndex += 1
        } else if enrollment.currentWeekIndex + 1 < program.weeks.count {
            enrollment.currentWeekIndex += 1
            enrollment.currentDayIndex = 0
        } else {
            activeProgramEnrollment = nil
            return
        }
        activeProgramEnrollment = enrollment
    }

    // MARK: - Stats

    var totalWorkoutsCompleted: Int {
        workoutLogs.filter { $0.isComplete }.count
    }

    var totalVolumeKg: Double {
        workoutLogs.flatMap { $0.blockLogs }
            .flatMap { $0.exerciseLogs }
            .flatMap { $0.setLogs }
            .compactMap { log -> Double? in
                guard log.completed, let kg = log.weightKg, let reps = log.reps else { return nil }
                return kg * Double(reps)
            }
            .reduce(0, +)
    }

    func workoutsThisWeek() -> Int {
        let start = Calendar.current.startOfWeek(for: Date())
        return workoutLogs.filter { $0.isComplete && $0.date >= start }.count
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

// MARK: - Calendar helper

private extension Calendar {
    func startOfWeek(for date: Date) -> Date {
        let comps = dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return self.date(from: comps) ?? date
    }
}

// MARK: - Program Enrollment

struct ProgramEnrollment: Codable {
    let programId: String
    let startDate: Date
    var currentWeekIndex: Int
    var currentDayIndex: Int
}
