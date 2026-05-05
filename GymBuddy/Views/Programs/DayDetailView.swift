import SwiftUI

struct DayDetailView: View {
    let day: ProgramDay
    let program: PrebuiltProgram
    @State private var showingSession = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                startButton
                if day.warmupId != nil || day.mobilityId != nil {
                    routinesSection
                    Divider()
                }
                blocksSection
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(day.title)
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(isPresented: $showingSession) {
            WorkoutSessionView(program: program, day: day)
        }
    }

    private var startButton: some View {
        Button {
            showingSession = true
        } label: {
            Label("Start Workout", systemImage: "play.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.accentColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(day.focus)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(day.blocks.count) blocks")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Text("Day \(day.dayNumber)")
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.accentColor.opacity(0.15))
                .foregroundStyle(Color.accentColor)
                .clipShape(Capsule())
        }
    }

    // MARK: - Warmup / Mobility

    private var routinesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Warmup & Mobility")
                .font(.headline)
                .fontWeight(.semibold)

            if let warmupId = day.warmupId,
               let warmup = program.warmupLibrary[warmupId] {
                RoutineCard(title: warmup.name, icon: "flame", color: .orange, items: warmup.exercises)
            }
            if let mobilityId = day.mobilityId,
               let mobility = program.mobilityLibrary[mobilityId] {
                RoutineCard(title: mobility.name, icon: "figure.flexibility", color: .purple, items: mobility.exercises)
            }
        }
    }

    // MARK: - Blocks

    private var blocksSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Workout")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(day.blocks) { block in
                BlockCard(block: block)
            }
        }
    }
}

// MARK: - Routine Card

struct RoutineCard: View {
    let title: String
    let icon: String
    let color: Color
    let items: [RoutineItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .font(.subheadline)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(items) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(color.opacity(0.4))
                            .frame(width: 5, height: 5)
                        Text(item.name)
                            .font(.caption)
                        Spacer()
                        if let reps = item.reps {
                            Text(reps.displayString)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        if item.perSide == true {
                            Text("/ side")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Block Card

struct BlockCard: View {
    let block: WorkoutBlock

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            blockHeader

            if let directive = block.directive {
                Text(directive)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .italic()
                    .padding(.top, 2)
            }

            if let cardio = block.cardio {
                CardioView(spec: cardio)
            }

            if let exercises = block.exercises, !exercises.isEmpty {
                if block.type == .superset || block.type == .giantSet || block.type == .circuit {
                    supersetView(exercises)
                } else {
                    ForEach(exercises) { exercise in
                        ExerciseBlockRow(exercise: exercise)
                    }
                }
            }

            if let notes = block.exercises?.first?.notes, block.exercises?.count == 1 {
                noteView(notes)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var blockHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: block.type.icon)
                .font(.subheadline)
                .foregroundStyle(block.type.color)
            Text(block.label ?? block.type.displayName)
                .font(.subheadline)
                .fontWeight(.semibold)
            Spacer()
            Text(block.type.displayName)
                .font(.caption2)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(block.type.color.opacity(0.15))
                .foregroundStyle(block.type.color)
                .clipShape(Capsule())
        }
    }

    private func supersetView(_ exercises: [ProgramExercise]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(exercises.indices, id: \.self) { i in
                if i > 0 {
                    HStack {
                        Spacer()
                        Image(systemName: "arrow.down")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        Spacer()
                    }
                }
                ExerciseBlockRow(exercise: exercises[i])
            }
        }
    }

    private func noteView(_ note: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "info.circle")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 1)
            Text(note)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Exercise Block Row

struct ExerciseBlockRow: View {
    let exercise: ProgramExercise

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(exercise.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if exercise.perSide == true {
                    Text("per side")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let onerm = exercise.onerm {
                    Text("1RM: \(onerm.replacingOccurrences(of: "_", with: " "))")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                ForEach(exercise.sets) { set in
                    SetRow(set: set)
                }
            }
        }
        .padding(10)
        .background(Color(.tertiarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct SetRow: View {
    let set: SetSpec

    var body: some View {
        HStack(spacing: 8) {
            if set.isWarmup == true {
                Image(systemName: "flame.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(.orange)
            } else {
                Text("\(set.setNumber)")
                    .font(.system(size: 11, weight: .medium))
                    .frame(width: 14)
                    .foregroundStyle(.secondary)
            }

            Text(set.reps.displayString + " reps")
                .font(.caption)
                .foregroundStyle(set.isWarmup == true ? .secondary : .primary)

            if let load = set.load, !load.displayString.isEmpty {
                Text("@ \(load.displayString)")
                    .font(.caption)
                    .foregroundStyle(.blue)
            }

            Spacer()

            if let rest = set.rest {
                Label(restString(rest), systemImage: "timer")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private func restString(_ seconds: Int) -> String {
        seconds >= 60 ? "\(seconds / 60)m rest" : "\(seconds)s rest"
    }
}

// MARK: - Cardio View

struct CardioView: View {
    let spec: CardioSpec

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(spec.modality)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                if let duration = spec.durationMinutes {
                    Text("\(duration) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if let intervals = spec.intervals, !intervals.isEmpty {
                ForEach(intervals) { interval in
                    Text("\(interval.rounds) × \(interval.workSeconds)s on / \(interval.restSeconds)s off")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            if let notes = spec.notes {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .italic()
            }
        }
        .padding(10)
        .background(Color(.tertiarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - BlockType Helpers

extension BlockType {
    var displayName: String {
        switch self {
        case .maxLift: return "Max Lift"
        case .superset: return "Superset"
        case .giantSet: return "Giant Set"
        case .circuit: return "Circuit"
        case .fascialPump: return "Pump"
        case .dropSet: return "Drop Set"
        case .single: return "Exercise"
        case .directive: return "Note"
        case .cardio: return "Cardio"
        }
    }

    var icon: String {
        switch self {
        case .maxLift: return "bolt.fill"
        case .superset: return "arrow.triangle.2.circlepath"
        case .giantSet: return "arrow.3.trianglepath"
        case .circuit: return "repeat.circle"
        case .fascialPump: return "drop.fill"
        case .dropSet: return "arrow.down.circle"
        case .single: return "dumbbell"
        case .directive: return "text.bubble"
        case .cardio: return "figure.run"
        }
    }

    var color: Color {
        switch self {
        case .maxLift: return .red
        case .superset: return .blue
        case .giantSet: return .purple
        case .circuit: return .orange
        case .fascialPump: return .pink
        case .dropSet: return .indigo
        case .single: return .gray
        case .directive: return .secondary
        case .cardio: return .green
        }
    }
}

#Preview {
    NavigationStack {
        if let program = ProgramService.shared.programs.first,
           let day = program.weeks.first?.days.first {
            DayDetailView(day: day, program: program)
        }
    }
}
