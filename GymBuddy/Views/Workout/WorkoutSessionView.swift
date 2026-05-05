import SwiftUI

struct WorkoutSessionView: View {
    @StateObject private var vm: WorkoutSessionViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showFinishConfirm = false

    init(program: PrebuiltProgram, day: ProgramDay) {
        _vm = StateObject(wrappedValue: WorkoutSessionViewModel(program: program, day: day))
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(Array(vm.day.blocks.enumerated()), id: \.element.id) { blockIdx, block in
                            if block.type == .directive {
                                DirectiveBlockView(block: block)
                            } else if block.type == .cardio {
                                CardioBlockView(block: block)
                            } else if let exercises = block.exercises, !exercises.isEmpty {
                                SessionBlockCard(
                                    block: block,
                                    blockIdx: blockIdx,
                                    blockLog: vm.log.blockLogs[safe: blockIdx],
                                    vm: vm
                                )
                            }
                        }
                        Color.clear.frame(height: 100)
                    }
                    .padding(16)
                }

                bottomBar
            }
            .navigationTitle(vm.day.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("End") { showFinishConfirm = true }
                        .foregroundStyle(.red)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Text(vm.elapsedFormatted)
                        .font(.system(.subheadline, design: .monospaced))
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                }
            }
            .alert("Finish Workout?", isPresented: $showFinishConfirm) {
                Button("Finish & Save", role: .none) { vm.finish(); dismiss() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your workout will be saved to your history.")
            }
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 0) {
            if vm.isResting {
                restBanner
            }
        }
        .background(.ultraThinMaterial)
    }

    private var restBanner: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Rest Timer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(restFormatted)
                    .font(.system(.title2, design: .monospaced))
                    .fontWeight(.bold)
                    .foregroundStyle(vm.restSecondsRemaining <= 10 ? .red : .primary)
            }
            Spacer()
            Button("Skip") { vm.skipRest() }
                .buttonStyle(.bordered)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    private var restFormatted: String {
        let s = vm.restSecondsRemaining
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

// MARK: - Session Block Card

struct SessionBlockCard: View {
    let block: WorkoutBlock
    let blockIdx: Int
    let blockLog: BlockLog?
    @ObservedObject var vm: WorkoutSessionViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            blockHeader

            if let exercises = block.exercises {
                ForEach(Array(exercises.enumerated()), id: \.element.id) { exIdx, exercise in
                    if exIdx > 0 && (block.type == .superset || block.type == .giantSet || block.type == .circuit) {
                        HStack { Spacer(); Image(systemName: "arrow.down").font(.caption2).foregroundStyle(.tertiary); Spacer() }
                    }
                    SessionExerciseCard(
                        exercise: exercise,
                        exerciseLog: blockLog?.exerciseLogs[safe: exIdx],
                        blockIdx: blockIdx,
                        exerciseIdx: exIdx,
                        vm: vm,
                        resolveWeight: vm.resolvedWeight
                    )
                }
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
}

// MARK: - Session Exercise Card

struct SessionExerciseCard: View {
    let exercise: ProgramExercise
    let exerciseLog: ExerciseLog?
    let blockIdx: Int
    let exerciseIdx: Int
    @ObservedObject var vm: WorkoutSessionViewModel
    let resolveWeight: (LoadSpec) -> Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(exercise.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if exercise.perSide == true {
                    Text("/ side")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if let onerm = exercise.onerm {
                    Text(onermSummary(onerm))
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }

            // Column headers
            HStack {
                Text("Set")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(width: 28, alignment: .leading)
                Text("Target")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("kg")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(width: 60, alignment: .trailing)
                Text("Reps")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, alignment: .trailing)
                Text("")
                    .frame(width: 28)
            }
            .padding(.horizontal, 4)

            ForEach(Array(exercise.sets.enumerated()), id: \.element.id) { setIdx, setSpec in
                let setLog = exerciseLog?.setLogs[safe: setIdx]
                SessionSetRow(
                    setSpec: setSpec,
                    setLog: setLog,
                    resolvedKg: setSpec.load.flatMap { resolveWeight($0) },
                    onComplete: {
                        vm.toggleSetComplete(blockIdx: blockIdx, exerciseIdx: exerciseIdx, setIdx: setIdx)
                    },
                    onWeightChange: { kg in
                        vm.updateWeight(blockIdx: blockIdx, exerciseIdx: exerciseIdx, setIdx: setIdx, kg: kg)
                    },
                    onRepsChange: { reps in
                        vm.updateReps(blockIdx: blockIdx, exerciseIdx: exerciseIdx, setIdx: setIdx, reps: reps)
                    }
                )
            }
        }
        .padding(10)
        .background(Color(.tertiarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func onermSummary(_ key: String) -> String {
        guard let kg = UserDataService.shared.oneRepMaxes.lifts[key] else {
            return "Set 1RM"
        }
        return "1RM: \(String(format: "%.0f", kg))kg"
    }
}

// MARK: - Session Set Row

struct SessionSetRow: View {
    let setSpec: SetSpec
    let setLog: SetLog?
    let resolvedKg: Double?
    let onComplete: () -> Void
    let onWeightChange: (Double?) -> Void
    let onRepsChange: (Int?) -> Void

    @State private var weightText: String = ""
    @State private var repsText: String = ""

    var isComplete: Bool { setLog?.completed ?? false }
    var isWarmup: Bool { setSpec.isWarmup ?? false }

    var body: some View {
        HStack(spacing: 6) {
            // Set number or warmup flame
            Group {
                if isWarmup {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.orange)
                } else {
                    Text("\(setSpec.setNumber)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(isComplete ? .green : .secondary)
                }
            }
            .frame(width: 28, alignment: .leading)

            // Target
            targetLabel
                .frame(maxWidth: .infinity, alignment: .leading)

            // Weight input
            TextField(resolvedKg.map { String(format: "%.1f", $0) } ?? "kg", text: $weightText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.system(.subheadline, design: .monospaced))
                .frame(width: 60)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(Color(.systemFill))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .onChange(of: weightText) { val in
                    onWeightChange(Double(val))
                }

            // Reps input
            TextField(setSpec.reps.displayString, text: $repsText)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(.system(.subheadline, design: .monospaced))
                .frame(width: 44)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(Color(.systemFill))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .onChange(of: repsText) { val in
                    onRepsChange(Int(val))
                }

            // Complete toggle
            Button(action: onComplete) {
                Image(systemName: isComplete ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isComplete ? .green : .secondary)
            }
            .frame(width: 28)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
        .opacity(isComplete ? 0.6 : 1.0)
        .onAppear {
            if let log = setLog {
                if let kg = log.weightKg { weightText = String(format: "%.1f", kg) }
                if let r = log.reps { repsText = "\(r)" }
            } else if let kg = resolvedKg {
                weightText = String(format: "%.1f", kg)
            }
        }
    }

    private var targetLabel: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(setSpec.reps.displayString)
                .font(.caption)
                .fontWeight(isWarmup ? .regular : .medium)
                .foregroundStyle(isWarmup ? .secondary : .primary)
            if let load = setSpec.load, !load.displayString.isEmpty {
                Text(load.displayString)
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
        }
    }
}

// MARK: - Directive Block

struct DirectiveBlockView: View {
    let block: WorkoutBlock
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.secondary)
            Text(block.directive ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .italic()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Cardio Block (session)

struct CardioBlockView: View {
    let block: WorkoutBlock
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "figure.run")
                    .foregroundStyle(.green)
                Text(block.label ?? "Cardio")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            if let cardio = block.cardio {
                CardioView(spec: cardio)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Safe subscript

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
