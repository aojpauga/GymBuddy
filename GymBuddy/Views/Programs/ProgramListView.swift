import SwiftUI

struct ProgramListView: View {
    private let programs = ProgramService.shared.programs
    @ObservedObject private var userData = UserDataService.shared
    @State private var showingOneRM = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    oneRMBanner
                    ForEach(programs) { program in
                        NavigationLink {
                            ProgramDetailView(program: program)
                        } label: {
                            ProgramCard(program: program)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Programs")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingOneRM = true
                    } label: {
                        Label("1RM", systemImage: "scalemass")
                    }
                }
            }
            .sheet(isPresented: $showingOneRM) {
                OneRMSetupView()
            }
        }
    }

    private var oneRMBanner: some View {
        let hasMaxes = !userData.oneRepMaxes.lifts.isEmpty
        return Button {
            showingOneRM = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: hasMaxes ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(hasMaxes ? .green : .orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text(hasMaxes ? "1RM Values Set" : "Set Your 1 Rep Maxes")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                    Text(hasMaxes ? "Tap to update your maxes" : "Required for percentage-based loading")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

struct ProgramCard: View {
    let program: PrebuiltProgram

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(program.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(program.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                goalBadge
            }

            Text(program.description)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            Divider()

            HStack(spacing: 20) {
                statItem(icon: "calendar", value: "\(program.durationWeeks)wk", label: "Duration")
                statItem(icon: "figure.strengthtraining.traditional", value: "\(program.daysPerWeek)d/wk", label: "Frequency")
                statItem(icon: "star", value: program.difficulty.displayName, label: "Level")
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var goalBadge: some View {
        Text(program.goal.displayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(goalColor.opacity(0.15))
            .foregroundStyle(goalColor)
            .clipShape(Capsule())
    }

    private var goalColor: Color {
        switch program.goal {
        case .lean: return .blue
        case .bulk: return .orange
        case .strength: return .red
        case .endurance: return .green
        }
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ProgramListView()
}
