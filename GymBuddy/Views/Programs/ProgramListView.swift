import SwiftUI

struct ProgramListView: View {
    private let programs = ProgramService.shared.programs

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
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
        }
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
