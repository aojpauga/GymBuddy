import SwiftUI

struct ExerciseListView: View {
    @StateObject private var viewModel = ExerciseViewModel()
    @State private var showingFilters = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar
                exerciseList
            }
            .navigationTitle("Exercise Library")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $viewModel.searchText, prompt: "Search exercises")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterButton
                }
            }
            .sheet(isPresented: $showingFilters) {
                ExerciseFilterView(viewModel: viewModel)
            }
        }
    }

    // MARK: - Filter Bar

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if viewModel.hasActiveFilters {
                    clearButton
                }
                ForEach(MuscleGroup.allCases) { muscle in
                    muscleChip(muscle)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color(.systemGroupedBackground))
    }

    private func muscleChip(_ muscle: MuscleGroup) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedMuscleGroup = viewModel.selectedMuscleGroup == muscle ? nil : muscle
            }
        } label: {
            Text(muscle.displayName)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    viewModel.selectedMuscleGroup == muscle
                        ? muscle.color
                        : Color(.secondarySystemGroupedBackground)
                )
                .foregroundStyle(
                    viewModel.selectedMuscleGroup == muscle ? .white : .primary
                )
                .clipShape(Capsule())
        }
    }

    private var clearButton: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.clearFilters()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "xmark")
                    .font(.caption2)
                Text("Clear")
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(.tertiarySystemGroupedBackground))
            .foregroundStyle(.secondary)
            .clipShape(Capsule())
        }
    }

    private var filterButton: some View {
        Button {
            showingFilters = true
        } label: {
            Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                .labelStyle(.iconOnly)
                .overlay(alignment: .topTrailing) {
                    if viewModel.activeFilterCount > 0 {
                        Text("\(viewModel.activeFilterCount)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 16, height: 16)
                            .background(Color.accentColor)
                            .clipShape(Circle())
                            .offset(x: 6, y: -6)
                    }
                }
        }
    }

    // MARK: - Exercise List

    private var exerciseList: some View {
        List {
            Section {
                ForEach(viewModel.filteredExercises) { exercise in
                    NavigationLink {
                        ExerciseDetailView(exercise: exercise)
                    } label: {
                        ExerciseRowView(exercise: exercise)
                    }
                }
            } header: {
                Text("\(viewModel.filteredExercises.count) exercises")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.plain)
        .overlay {
            if viewModel.filteredExercises.isEmpty {
                emptyState
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("No exercises found")
                .font(.headline)
            Text("Try adjusting your search or filters")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if viewModel.hasActiveFilters {
                Button("Clear Filters") {
                    viewModel.clearFilters()
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 4)
            }
        }
        .padding()
    }
}

// MARK: - Exercise Row

struct ExerciseRowView: View {
    let exercise: Exercise

    var body: some View {
        HStack(spacing: 12) {
            muscleIndicator
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.body)
                    .fontWeight(.medium)
                HStack(spacing: 6) {
                    ForEach(exercise.primaryMuscles, id: \.self) { muscle in
                        Text(muscle.displayName)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(muscle.color.opacity(0.15))
                            .foregroundStyle(muscle.color)
                            .clipShape(Capsule())
                    }
                    Spacer()
                    difficultyDot
                    Text(exercise.equipment.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }

    private var muscleIndicator: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(exercise.primaryMuscles.first?.color ?? .gray)
            .frame(width: 4, height: 44)
    }

    private var difficultyDot: some View {
        Circle()
            .fill(exercise.difficulty.color)
            .frame(width: 8, height: 8)
    }
}

// MARK: - Filter Sheet

struct ExerciseFilterView: View {
    @ObservedObject var viewModel: ExerciseViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Muscle Group") {
                    ForEach(MuscleGroup.allCases) { muscle in
                        filterRow(
                            label: muscle.displayName,
                            color: muscle.color,
                            isSelected: viewModel.selectedMuscleGroup == muscle
                        ) {
                            viewModel.selectedMuscleGroup = viewModel.selectedMuscleGroup == muscle ? nil : muscle
                        }
                    }
                }

                Section("Equipment") {
                    ForEach(Equipment.allCases) { equipment in
                        filterRow(
                            label: equipment.displayName,
                            color: .accentColor,
                            isSelected: viewModel.selectedEquipment == equipment
                        ) {
                            viewModel.selectedEquipment = viewModel.selectedEquipment == equipment ? nil : equipment
                        }
                    }
                }

                Section("Difficulty") {
                    ForEach(Difficulty.allCases) { difficulty in
                        filterRow(
                            label: difficulty.displayName,
                            color: difficulty.color,
                            isSelected: viewModel.selectedDifficulty == difficulty
                        ) {
                            viewModel.selectedDifficulty = viewModel.selectedDifficulty == difficulty ? nil : difficulty
                        }
                    }
                }

                Section("Category") {
                    ForEach(ExerciseCategory.allCases) { category in
                        filterRow(
                            label: category.displayName,
                            color: .accentColor,
                            isSelected: viewModel.selectedCategory == category
                        ) {
                            viewModel.selectedCategory = viewModel.selectedCategory == category ? nil : category
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if viewModel.hasActiveFilters {
                        Button("Clear All") {
                            viewModel.clearFilters()
                        }
                        .foregroundStyle(.red)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func filterRow(label: String, color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .foregroundStyle(.primary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(color)
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    ExerciseListView()
}
