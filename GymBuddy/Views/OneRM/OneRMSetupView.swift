import SwiftUI

private struct LiftEntry: Identifiable {
    let id: String
    let displayName: String
    let exerciseName: String
    let icon: String
}

private let liftEntries: [LiftEntry] = [
    LiftEntry(id: "bench_press",     displayName: "Bench Press",          exerciseName: "Barbell Bench Press",         icon: "arrow.up.and.down"),
    LiftEntry(id: "incline_bench",   displayName: "Incline Bench",        exerciseName: "Incline Barbell Bench Press", icon: "arrow.up.right"),
    LiftEntry(id: "overhead_press",  displayName: "Overhead Press",       exerciseName: "Barbell OHP",                 icon: "arrow.up.circle"),
    LiftEntry(id: "back_squat",      displayName: "Back Squat",           exerciseName: "Barbell Back Squat",          icon: "figure.strengthtraining.traditional"),
    LiftEntry(id: "front_squat",     displayName: "Front Squat",          exerciseName: "Front Squat",                 icon: "figure.strengthtraining.traditional"),
    LiftEntry(id: "deadlift",        displayName: "Deadlift",             exerciseName: "Deadlift",                    icon: "arrow.down.to.line"),
    LiftEntry(id: "chin_up",         displayName: "Weighted Chin-Up",     exerciseName: "Chin-Up (added weight)",      icon: "arrow.up.circle.fill"),
    LiftEntry(id: "strict_pullups",  displayName: "Strict Pull-Up",       exerciseName: "Max reps (bodyweight)",       icon: "figure.pull.up"),
]

struct OneRMSetupView: View {
    @ObservedObject private var userData = UserDataService.shared
    @Environment(\.dismiss) private var dismiss
    @State private var drafts: [String: String] = [:]
    @State private var unit: WeightUnit = .kg

    enum WeightUnit: String, CaseIterable {
        case kg, lbs
        var factor: Double { self == .kg ? 1.0 : 0.453592 }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Unit", selection: $unit) {
                        ForEach(WeightUnit.allCases, id: \.self) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Weight Unit")
                } footer: {
                    Text("All values stored internally in kg.")
                }

                Section {
                    ForEach(liftEntries) { entry in
                        liftRow(entry)
                    }
                } header: {
                    Text("Your 1 Rep Maxes")
                } footer: {
                    Text("Enter your best single rep max. The program will calculate working weights automatically.")
                }
            }
            .navigationTitle("1RM Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        commitDrafts()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear { loadDrafts() }
        }
    }

    private func liftRow(_ entry: LiftEntry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: entry.icon)
                .foregroundStyle(Color.accentColor)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.displayName)
                    .font(.subheadline)
                Text(entry.exerciseName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 4) {
                TextField("0", text: binding(for: entry.id))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 64)
                Text(unit.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func binding(for key: String) -> Binding<String> {
        Binding(
            get: {
                if let storedKg = userData.oneRepMaxes.lifts[key] {
                    let display = storedKg / unit.factor
                    return drafts[key] ?? String(format: "%.1f", display)
                }
                return drafts[key] ?? ""
            },
            set: { drafts[key] = $0 }
        )
    }

    private func loadDrafts() {
        for entry in liftEntries {
            if let kg = userData.oneRepMaxes.lifts[entry.id] {
                let display = kg / unit.factor
                drafts[entry.id] = String(format: "%.1f", display)
            }
        }
    }

    private func commitDrafts() {
        for entry in liftEntries {
            if let text = drafts[entry.id],
               let value = Double(text), value > 0 {
                let kg = value * unit.factor
                userData.set1RM(kg, for: entry.id)
            }
        }
    }
}

#Preview {
    OneRMSetupView()
}
