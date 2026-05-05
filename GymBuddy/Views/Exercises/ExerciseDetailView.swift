import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                Divider()
                musclesSection
                Divider()
                detailBadgesSection
                Divider()
                instructionsSection
                if !exercise.tips.isEmpty {
                    Divider()
                    tipsSection
                }
            }
            .padding(16)
        }
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    difficultyBadge
                    categoryBadge
                }
                Text(exercise.equipment.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            splitBadge
        }
    }

    private var difficultyBadge: some View {
        Text(exercise.difficulty.displayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(exercise.difficulty.color.opacity(0.15))
            .foregroundStyle(exercise.difficulty.color)
            .clipShape(Capsule())
    }

    private var categoryBadge: some View {
        Text(exercise.category.displayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color(.secondarySystemGroupedBackground))
            .foregroundStyle(.secondary)
            .clipShape(Capsule())
    }

    private var splitBadge: some View {
        let split = exercise.primaryMuscles.first?.splitCategory ?? .core
        return VStack(spacing: 4) {
            Image(systemName: split.icon)
                .font(.title2)
                .foregroundStyle(exercise.primaryMuscles.first?.color ?? .gray)
            Text(split.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
        .frame(width: 56, height: 56)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Muscles

    private var musclesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("Muscles")
            VStack(alignment: .leading, spacing: 8) {
                muscleRow(label: "Primary", muscles: exercise.primaryMuscles, isPrimary: true)
                if !exercise.secondaryMuscles.isEmpty {
                    muscleRow(label: "Secondary", muscles: exercise.secondaryMuscles, isPrimary: false)
                }
            }
        }
    }

    private func muscleRow(label: String, muscles: [MuscleGroup], isPrimary: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 62, alignment: .leading)
                .padding(.top, 4)
            FlowLayout(spacing: 6) {
                ForEach(muscles, id: \.self) { muscle in
                    Text(muscle.displayName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(isPrimary ? muscle.color.opacity(0.15) : Color(.tertiarySystemGroupedBackground))
                        .foregroundStyle(isPrimary ? muscle.color : Color.secondary)
                        .clipShape(Capsule())
                }
            }
        }
    }

    // MARK: - Detail Badges

    private var detailBadgesSection: some View {
        HStack(spacing: 12) {
            detailBadge(
                icon: "dumbbell",
                label: "Equipment",
                value: exercise.equipment.displayName
            )
            detailBadge(
                icon: "chart.bar",
                label: "Category",
                value: exercise.category.displayName
            )
            detailBadge(
                icon: "star",
                label: "Level",
                value: exercise.difficulty.displayName,
                color: exercise.difficulty.color
            )
        }
    }

    private func detailBadge(icon: String, label: String, value: String, color: Color = .accentColor) -> some View {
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
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Instructions

    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("How to Perform")
            Text(exercise.instructions)
                .font(.body)
                .lineSpacing(4)
        }
    }

    // MARK: - Tips

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("Tips")
            VStack(alignment: .leading, spacing: 8) {
                ForEach(exercise.tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.caption)
                            .padding(.top, 3)
                        Text(tip)
                            .font(.subheadline)
                            .lineSpacing(3)
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .fontWeight(.semibold)
    }
}

// MARK: - Flow Layout for muscle chips

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(exercise: Exercise(
            id: "barbell_bench_press",
            name: "Barbell Bench Press",
            primaryMuscles: [.chest],
            secondaryMuscles: [.shoulders, .triceps],
            equipment: .barbell,
            difficulty: .intermediate,
            category: .compound,
            instructions: "Lie flat on a bench with your eyes under the bar. Lower the bar to your mid-chest under control, then press back up.",
            tips: ["Keep your feet flat on the floor", "Maintain a slight arch in your lower back"]
        ))
    }
}
