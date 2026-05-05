import SwiftUI

struct WorkoutHistoryView: View {
    @ObservedObject private var userData = UserDataService.shared

    private var completedLogs: [WorkoutLog] {
        userData.workoutLogs.filter { $0.isComplete }.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            Group {
                if completedLogs.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(groupedByMonth, id: \.month) { group in
                            Section(group.month) {
                                ForEach(group.logs) { log in
                                    NavigationLink {
                                        WorkoutLogDetailView(log: log)
                                    } label: {
                                        HistoryRowView(log: log)
                                    }
                                }
                                .onDelete { offsets in deleteLog(in: group.logs, at: offsets) }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("No Workouts Yet")
                .font(.headline)
            Text("Complete a workout to see it here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }

    private struct MonthGroup {
        let month: String
        let logs: [WorkoutLog]
    }

    private var groupedByMonth: [MonthGroup] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        var dict: [(String, [WorkoutLog])] = []
        var seenKeys: [String] = []
        for log in completedLogs {
            let key = formatter.string(from: log.date)
            if let idx = seenKeys.firstIndex(of: key) {
                dict[idx].1.append(log)
            } else {
                seenKeys.append(key)
                dict.append((key, [log]))
            }
        }
        return dict.map { MonthGroup(month: $0.0, logs: $0.1) }
    }

    private func deleteLog(in logs: [WorkoutLog], at offsets: IndexSet) {
        let ids = offsets.map { logs[$0].id }
        userData.workoutLogs.removeAll { ids.contains($0.id) }
    }
}

struct HistoryRowView: View {
    let log: WorkoutLog

    private var program: PrebuiltProgram? { ProgramService.shared.program(id: log.programId) }
    private var day: ProgramDay? { program?.weeks.flatMap { $0.days }.first { $0.id == log.programDayId } }

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(day?.title ?? "Workout")
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack(spacing: 8) {
                    Text(log.date, style: .date)
                    if let dur = log.durationSeconds {
                        Text("·")
                        Text(formatDuration(dur))
                    }
                    Text("·")
                    Text("\(completedSets) sets")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            if totalVolume > 0 {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatVolume(totalVolume))
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text("volume")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }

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

#Preview {
    WorkoutHistoryView()
}
