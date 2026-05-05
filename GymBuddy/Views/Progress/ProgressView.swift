import SwiftUI
import Charts

private let trackedLifts: [(key: String, label: String)] = [
    ("bench_press",    "Bench Press"),
    ("deadlift",       "Deadlift"),
    ("back_squat",     "Back Squat"),
    ("overhead_press", "OHP"),
    ("chin_up",        "Chin-Up"),
    ("front_squat",    "Front Squat"),
    ("incline_bench",  "Incline Bench"),
]

struct GymProgressView: View {
    @ObservedObject private var userData = UserDataService.shared
    @State private var selectedLift: String = "bench_press"
    @State private var showingOneRM = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    oneRMSummarySection
                    strengthChartSection
                    volumeChartSection
                    workoutFrequencySection
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingOneRM = true } label: {
                        Label("Update 1RM", systemImage: "pencil")
                    }
                }
            }
            .sheet(isPresented: $showingOneRM) {
                OneRMSetupView()
            }
        }
    }

    // MARK: - 1RM Summary Grid

    private var oneRMSummarySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Current 1 Rep Maxes")
                .font(.headline)
                .fontWeight(.semibold)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(trackedLifts, id: \.key) { lift in
                    OneRMTileView(liftKey: lift.key, label: lift.label)
                }
            }
        }
    }

    // MARK: - Strength Chart

    private var strengthChartSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Strength Over Time")
                .font(.headline)
                .fontWeight(.semibold)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(trackedLifts, id: \.key) { lift in
                        Button {
                            selectedLift = lift.key
                        } label: {
                            Text(lift.label)
                                .font(.caption)
                                .fontWeight(.medium)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(selectedLift == lift.key ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                                .foregroundStyle(selectedLift == lift.key ? .white : .primary)
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            let records = userData.history(for: selectedLift)
            if records.isEmpty {
                emptyChartPlaceholder(message: "No 1RM data yet.\nSet your maxes to start tracking.")
            } else {
                Chart(records) { record in
                    LineMark(
                        x: .value("Date", record.date),
                        y: .value("kg", record.weightKg)
                    )
                    .foregroundStyle(Color.accentColor)
                    .interpolationMethod(.catmullRom)
                    PointMark(
                        x: .value("Date", record.date),
                        y: .value("kg", record.weightKg)
                    )
                    .foregroundStyle(Color.accentColor)
                }
                .chartYAxisLabel("kg")
                .frame(height: 200)
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Volume Chart

    private var volumeChartSection: some View {
        let weeklyVolume = computeWeeklyVolume()
        return VStack(alignment: .leading, spacing: 10) {
            Text("Weekly Volume")
                .font(.headline)
                .fontWeight(.semibold)

            if weeklyVolume.isEmpty {
                emptyChartPlaceholder(message: "Complete workouts to see\nyour volume trend.")
            } else {
                Chart(weeklyVolume, id: \.week) { item in
                    BarMark(
                        x: .value("Week", item.week, unit: .weekOfYear),
                        y: .value("Volume (kg)", item.volumeKg)
                    )
                    .foregroundStyle(Color.accentColor.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .weekOfYear)) { _ in
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    }
                }
                .chartYAxisLabel("kg")
                .frame(height: 180)
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Frequency Chart

    private var workoutFrequencySection: some View {
        let dailyCounts = computeDailyFrequency()
        return VStack(alignment: .leading, spacing: 10) {
            Text("Workout Frequency")
                .font(.headline)
                .fontWeight(.semibold)

            if dailyCounts.isEmpty {
                emptyChartPlaceholder(message: "Complete workouts to see\nyour training frequency.")
            } else {
                Chart(dailyCounts, id: \.date) { item in
                    BarMark(
                        x: .value("Date", item.date, unit: .day),
                        y: .value("Workouts", item.count)
                    )
                    .foregroundStyle(Color.green.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
                .chartYScale(domain: 0...2)
                .frame(height: 120)
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Data computation

    private func computeWeeklyVolume() -> [(week: Date, volumeKg: Double)] {
        let cal = Calendar.current
        var byWeek: [Date: Double] = [:]
        for log in userData.workoutLogs where log.isComplete {
            let weekStart = cal.dateInterval(of: .weekOfYear, for: log.date)?.start ?? log.date
            let vol = log.blockLogs.flatMap { $0.exerciseLogs }.flatMap { $0.setLogs }
                .compactMap { s -> Double? in
                    guard s.completed, let kg = s.weightKg, let reps = s.reps else { return nil }
                    return kg * Double(reps)
                }.reduce(0, +)
            byWeek[weekStart, default: 0] += vol
        }
        return byWeek.sorted { $0.key < $1.key }.map { (week: $0.key, volumeKg: $0.value) }
    }

    private func computeDailyFrequency() -> [(date: Date, count: Int)] {
        let cal = Calendar.current
        let last30 = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        var byDay: [Date: Int] = [:]
        for log in userData.workoutLogs where log.isComplete && log.date >= last30 {
            let day = cal.startOfDay(for: log.date)
            byDay[day, default: 0] += 1
        }
        return byDay.sorted { $0.key < $1.key }.map { (date: $0.key, count: $0.value) }
    }

    private func emptyChartPlaceholder(message: String) -> some View {
        Text(message)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 1RM Tile

struct OneRMTileView: View {
    let liftKey: String
    let label: String
    @ObservedObject private var userData = UserDataService.shared

    private var current: Double? { userData.oneRepMaxes.lifts[liftKey] }
    private var history: [OneRMRecord] { userData.history(for: liftKey) }

    private var change: Double? {
        guard history.count >= 2,
              let first = history.first?.weightKg,
              let last = history.last?.weightKg else { return nil }
        return last - first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            if let kg = current {
                Text(String(format: "%.0fkg", kg))
                    .font(.title3)
                    .fontWeight(.bold)
            } else {
                Text("—")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(.secondary)
            }

            if let delta = change {
                HStack(spacing: 3) {
                    Image(systemName: delta >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 9))
                    Text(String(format: "%+.1fkg", delta))
                        .font(.caption2)
                }
                .foregroundStyle(delta >= 0 ? .green : .red)
            }

            if !history.isEmpty {
                Chart(history) { r in
                    LineMark(x: .value("", r.date), y: .value("", r.weightKg))
                        .foregroundStyle(Color.accentColor)
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(height: 30)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    GymProgressView()
}
