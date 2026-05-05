import SwiftUI

struct WorkoutLogDetailView: View {
    let log: WorkoutLog

    private var program: PrebuiltProgram? { ProgramService.shared.program(id: log.programId) }
    private var day: ProgramDay? { program?.weeks.flatMap { $0.days }.first { $0.id == log.programDayId } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                summarySection
                Divider()
                blocksSection
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(day?.title ?? "Workout")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Summary

    private var summarySection: some View {
        HStack(spacing: 12) {
            summaryBadge(icon: "calendar", value: log.date.formatted(date: .abbreviated, time: .omitted), label: "Date")
            if let dur = log.durationSeconds {
                summaryBadge(icon: "clock", value: formatDuration(dur), label: "Duration")
            }
            summaryBadge(icon: "scalemass", value: formatVolume(totalVolume), label: "Volume")
            summaryBadge(icon: "checkmark.circle", value: "\(completedSets)", label: "Sets Done")
        }
    }

    private func summaryBadge(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.title3).foregroundStyle(Color.accentColor)
            Text(value).font(.caption).fontWeight(.semibold)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Blocks

    private var blocksSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Sets Logged")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(log.blockLogs) { blockLog in
                if !blockLog.exerciseLogs.isEmpty {
                    LogBlockCard(blockLog: blockLog)
                }
            }
        }
    }

    // MARK: - Computed

    private var totalVolume: Double {
        log.blockLogs.flatMap { $0.exerciseLogs }.flatMap { $0.setLogs }
            .compactMap { s -> Double? in
                guard s.completed, let kg = s.weightKg, let reps = s.reps else { return nil }
                return kg * Double(reps)
            }.reduce(0, +)
    }

    private var completedSets: Int {
        log.blockLogs.flatMap { $0.exerciseLogs }.flatMap { $0.setLogs }.filter { $0.completed }.count
    }

    private func formatDuration(_ s: Int) -> String {
        s >= 3600 ? String(format: "%dh%02dm", s / 3600, (s % 3600) / 60) : "\(s / 60)m"
    }

    private func formatVolume(_ kg: Double) -> String {
        kg >= 1000 ? String(format: "%.1ft", kg / 1000) : "\(Int(kg))kg"
    }
}

struct LogBlockCard: View {
    let blockLog: BlockLog

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(blockLog.exerciseLogs) { exLog in
                if exLog.setLogs.contains(where: { $0.completed }) {
                    LogExerciseSection(exLog: exLog)
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct LogExerciseSection: View {
    let exLog: ExerciseLog

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(exLog.exerciseName)
                .font(.subheadline)
                .fontWeight(.medium)
            ForEach(exLog.setLogs.filter { $0.completed }) { setLog in
                HStack(spacing: 8) {
                    if setLog.isWarmup {
                        Image(systemName: "flame.fill").font(.system(size: 10)).foregroundStyle(.orange)
                    } else {
                        Text("\(setLog.setNumber)").font(.caption2).foregroundStyle(.secondary).frame(width: 14)
                    }
                    if let kg = setLog.weightKg {
                        Text(String(format: "%.1fkg", kg)).font(.caption).fontWeight(.medium)
                    }
                    if let reps = setLog.reps {
                        Text("× \(reps)").font(.caption).foregroundStyle(.secondary)
                    }
                    if let kg = setLog.weightKg, let reps = setLog.reps {
                        Spacer()
                        Text(String(format: "%.0fkg vol", kg * Double(reps))).font(.caption2).foregroundStyle(.tertiary)
                    } else {
                        Spacer()
                    }
                }
            }
        }
    }
}
