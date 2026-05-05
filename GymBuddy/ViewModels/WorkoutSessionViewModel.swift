import Foundation
import Combine

@MainActor
class WorkoutSessionViewModel: ObservableObject {
    let program: PrebuiltProgram
    let day: ProgramDay

    @Published var log: WorkoutLog
    @Published var elapsedSeconds: Int = 0
    @Published var restSecondsRemaining: Int = 0
    @Published var isResting: Bool = false
    @Published var isFinished: Bool = false

    private var startTime: Date = Date()
    private var timer: AnyCancellable?
    private var restTimer: AnyCancellable?

    init(program: PrebuiltProgram, day: ProgramDay) {
        self.program = program
        self.day = day
        self.log = WorkoutLog(
            id: UUID().uuidString,
            programId: program.id,
            programDayId: day.id,
            date: Date(),
            blockLogs: WorkoutSessionViewModel.buildEmptyLog(day: day)
        )
        startClock()
    }

    // MARK: - Clock

    private func startClock() {
        startTime = Date()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.elapsedSeconds = Int(Date().timeIntervalSince(self.startTime))
                if self.restSecondsRemaining > 0 {
                    self.restSecondsRemaining -= 1
                    if self.restSecondsRemaining == 0 {
                        self.isResting = false
                    }
                }
            }
    }

    func startRest(seconds: Int) {
        restSecondsRemaining = seconds
        isResting = true
    }

    func skipRest() {
        restSecondsRemaining = 0
        isResting = false
    }

    // MARK: - Set Logging

    func toggleSetComplete(blockIdx: Int, exerciseIdx: Int, setIdx: Int) {
        log.blockLogs[blockIdx].exerciseLogs[exerciseIdx].setLogs[setIdx].completed.toggle()
        let set = log.blockLogs[blockIdx].exerciseLogs[exerciseIdx].setLogs[setIdx]
        if set.completed, let restSec = day.blocks[blockIdx].exercises?[exerciseIdx].sets[setIdx].rest {
            startRest(seconds: restSec)
        }
    }

    func updateWeight(blockIdx: Int, exerciseIdx: Int, setIdx: Int, kg: Double?) {
        log.blockLogs[blockIdx].exerciseLogs[exerciseIdx].setLogs[setIdx].weightKg = kg
    }

    func updateReps(blockIdx: Int, exerciseIdx: Int, setIdx: Int, reps: Int?) {
        log.blockLogs[blockIdx].exerciseLogs[exerciseIdx].setLogs[setIdx].reps = reps
    }

    // MARK: - Finish

    func finish() {
        log.durationSeconds = elapsedSeconds
        let svc = UserDataService.shared
        svc.save(log: log)
        if svc.activeProgramEnrollment?.programId == program.id {
            svc.advanceEnrollment()
        }
        isFinished = true
        timer?.cancel()
    }

    // MARK: - Helpers

    var elapsedFormatted: String {
        let h = elapsedSeconds / 3600
        let m = (elapsedSeconds % 3600) / 60
        let s = elapsedSeconds % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%d:%02d", m, s)
    }

    var resolvedWeight: (LoadSpec) -> Double? {
        return { UserDataService.shared.resolvedWeight(for: $0) }
    }

    private static func buildEmptyLog(day: ProgramDay) -> [BlockLog] {
        day.blocks.map { block in
            BlockLog(
                id: UUID().uuidString,
                blockId: block.id,
                exerciseLogs: (block.exercises ?? []).map { exercise in
                    ExerciseLog(
                        id: UUID().uuidString,
                        exerciseId: exercise.exerciseId,
                        exerciseName: exercise.exerciseName,
                        setLogs: exercise.sets.map { set in
                            SetLog(
                                id: UUID().uuidString,
                                setNumber: set.setNumber,
                                weightKg: nil,
                                reps: nil,
                                rpe: nil,
                                completed: false,
                                isWarmup: set.isWarmup ?? false
                            )
                        }
                    )
                }
            )
        }
    }
}
