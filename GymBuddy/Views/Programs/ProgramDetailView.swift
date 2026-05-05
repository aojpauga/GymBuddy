import SwiftUI

struct ProgramDetailView: View {
    let program: PrebuiltProgram
    @State private var expandedWeek: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                overviewSection
                Divider()
                weeksSection
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(program.name)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Overview

    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(program.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                overviewBadge(icon: "calendar", value: "\(program.durationWeeks)", label: "Weeks")
                overviewBadge(icon: "figure.strengthtraining.traditional", value: "\(program.daysPerWeek)", label: "Days/Week")
                overviewBadge(icon: "star", value: program.difficulty.displayName, label: "Level", color: program.difficulty.color)
                overviewBadge(icon: "target", value: program.goal.displayName, label: "Goal")
            }
        }
    }

    private func overviewBadge(icon: String, value: String, label: String, color: Color = .accentColor) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Weeks

    private var weeksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Program Schedule")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(program.weeks) { week in
                WeekAccordion(
                    week: week,
                    program: program,
                    isExpanded: expandedWeek == week.id
                ) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        expandedWeek = expandedWeek == week.id ? nil : week.id
                    }
                }
            }
        }
    }
}

// MARK: - Week Accordion

struct WeekAccordion: View {
    let week: ProgramWeek
    let program: PrebuiltProgram
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onToggle) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(week.label)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        Text("\(week.days.count) training days")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if week.isDeload {
                        Text("Deload")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.green.opacity(0.15))
                            .foregroundStyle(.green)
                            .clipShape(Capsule())
                    }
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(14)
            }

            if isExpanded {
                Divider().padding(.horizontal, 14)
                VStack(spacing: 8) {
                    ForEach(week.days) { day in
                        NavigationLink {
                            DayDetailView(day: day, program: program)
                        } label: {
                            DayRow(day: day)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
            }
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct DayRow: View {
    let day: ProgramDay

    var body: some View {
        HStack(spacing: 12) {
            Text("D\(day.dayNumber)")
                .font(.caption2)
                .fontWeight(.bold)
                .frame(width: 28, height: 28)
                .background(Color.accentColor.opacity(0.15))
                .foregroundStyle(Color.accentColor)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(day.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                Text(day.focus)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 6) {
                Text("\(day.blocks.count) blocks")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    NavigationStack {
        ProgramDetailView(program: ProgramService.shared.programs[0])
    }
}
