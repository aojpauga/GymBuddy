import SwiftUI

struct HomeView: View {
    @ObservedObject private var userData = UserDataService.shared
    @State private var showingProgramPicker = false
    @State private var showingSession = false
    @State private var sessionDay: ProgramDay?
    @State private var sessionProgram: PrebuiltProgram?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let enrollment = userData.activeProgramEnrollment,
                       let program = ProgramService.shared.program(id: enrollment.programId) {
                        activeProgramSection(enrollment: enrollment, program: program)
                    } else {
                        noProgramBanner
                    }
                    statsSection
                    recentSection
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("GymBuddy")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingProgramPicker) {
                ProgramPickerSheet()
            }
            .fullScreenCover(isPresented: $showingSession) {
                if let p = sessionProgram, let d = sessionDay {
                    WorkoutSessionView(program: p, day: d)
                }
            }
        }
    }

    // MARK: - Active Program

    private func activeProgramSection(enrollment: ProgramEnrollment, program: PrebuiltProgram) -> some View {
        VStack(spacing: 12) {
            programHeaderCard(program: program, enrollment: enrollment)
            if let day = currentDay(enrollment: enrollment, program: program) {
                nextWorkoutCard(day: day, program: program)
            }
        }
    }

    private func programHeaderCard(program: PrebuiltProgram, enrollment: ProgramEnrollment) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(program.name)
                    .font(.headline)
                    .fontWeight(.bold)
                let week = enrollment.currentWeekIndex + 1
                let day = enrollment.currentDayIndex + 1
                Text("Week \(week) of \(program.durationWeeks) · Day \(day)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            CircularProgressView(
                value: Double(enrollment.currentWeekIndex * 6 + enrollment.currentDayIndex),
                total: Double(program.durationWeeks * program.daysPerWeek)
            )
            .frame(width: 48, height: 48)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func nextWorkoutCard(day: ProgramDay, program: PrebuiltProgram) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Next Up")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(day.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text(day.focus)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(day.blocks.count) blocks")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Button {
                sessionProgram = program
                sessionDay = day
                showingSession = true
            } label: {
                Label("Start Workout", systemImage: "play.fill")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var noProgramBanner: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.strengthtraining.traditional")
                .font(.system(size: 36))
                .foregroundStyle(Color.accentColor)
            Text("No Active Program")
                .font(.headline)
            Text("Start a program to track your progress and get guided workouts.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Browse Programs") { showingProgramPicker = true }
                .buttonStyle(.borderedProminent)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Stats

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("This Week")
                .font(.headline)
                .fontWeight(.semibold)

            HStack(spacing: 12) {
                statCard(value: "\(userData.workoutsThisWeek())", label: "Workouts", icon: "checkmark.circle.fill", color: .green)
                statCard(value: "\(userData.totalWorkoutsCompleted)", label: "Total Sessions", icon: "calendar", color: .blue)
                statCard(value: formatVolume(userData.totalVolumeKg), label: "Total Volume", icon: "scalemass", color: .orange)
            }
        }
    }

    private func statCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Recent

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent Workouts")
                .font(.headline)
                .fontWeight(.semibold)

            let recent = userData.workoutLogs.filter { $0.isComplete }.prefix(5)
            if recent.isEmpty {
                Text("No completed workouts yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(recent) { log in
                    NavigationLink {
                        WorkoutLogDetailView(log: log)
                    } label: {
                        LogRowView(log: log)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Helpers

    private func currentDay(enrollment: ProgramEnrollment, program: PrebuiltProgram) -> ProgramDay? {
        program.weeks[safe: enrollment.currentWeekIndex]?.days[safe: enrollment.currentDayIndex]
    }

    private func formatVolume(_ kg: Double) -> String {
        kg >= 1000 ? String(format: "%.1ft", kg / 1000) : "\(Int(kg))kg"
    }
}

// MARK: - Circular Progress

struct CircularProgressView: View {
    let value: Double
    let total: Double

    var progress: Double { total > 0 ? min(value / total, 1.0) : 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.accentColor.opacity(0.2), lineWidth: 4)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color.accentColor)
        }
    }
}

// MARK: - Log Row

struct LogRowView: View {
    let log: WorkoutLog

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .font(.title3)

            VStack(alignment: .leading, spacing: 3) {
                Text(programDayTitle)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(log.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let dur = log.durationSeconds {
                Text(formatDuration(dur))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var programDayTitle: String {
        let program = ProgramService.shared.program(id: log.programId)
        let day = program?.weeks.flatMap { $0.days }.first { $0.id == log.programDayId }
        return day?.title ?? "Workout"
    }

    private func formatDuration(_ s: Int) -> String {
        s >= 3600 ? String(format: "%dh %dm", s / 3600, (s % 3600) / 60) : String(format: "%dm", s / 60)
    }
}

// MARK: - Program Picker Sheet

struct ProgramPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    private let programs = ProgramService.shared.programs

    var body: some View {
        NavigationStack {
            List(programs) { program in
                Button {
                    UserDataService.shared.enroll(in: program)
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(program.name).font(.subheadline).fontWeight(.semibold).foregroundStyle(.primary)
                            Text("\(program.durationWeeks) weeks · \(program.daysPerWeek) days/week").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "arrow.right.circle").foregroundStyle(.accentColor)
                    }
                }
            }
            .navigationTitle("Start a Program")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cancel") { dismiss() } } }
        }
    }
}

#Preview {
    HomeView()
}
