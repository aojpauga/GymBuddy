import Foundation
import Combine

class ExerciseViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedMuscleGroup: MuscleGroup?
    @Published var selectedEquipment: Equipment?
    @Published var selectedDifficulty: Difficulty?
    @Published var selectedCategory: ExerciseCategory?

    private let service = ExerciseService.shared

    var filteredExercises: [Exercise] {
        var results = searchText.isEmpty ? service.exercises : service.search(searchText)

        if let muscle = selectedMuscleGroup {
            results = results.filter {
                $0.primaryMuscles.contains(muscle) || $0.secondaryMuscles.contains(muscle)
            }
        }
        if let equipment = selectedEquipment {
            results = results.filter { $0.equipment == equipment }
        }
        if let difficulty = selectedDifficulty {
            results = results.filter { $0.difficulty == difficulty }
        }
        if let category = selectedCategory {
            results = results.filter { $0.category == category }
        }

        return results.sorted { $0.name < $1.name }
    }

    var hasActiveFilters: Bool {
        selectedMuscleGroup != nil || selectedEquipment != nil ||
        selectedDifficulty != nil || selectedCategory != nil
    }

    var activeFilterCount: Int {
        [selectedMuscleGroup != nil, selectedEquipment != nil,
         selectedDifficulty != nil, selectedCategory != nil]
            .filter { $0 }.count
    }

    func clearFilters() {
        selectedMuscleGroup = nil
        selectedEquipment = nil
        selectedDifficulty = nil
        selectedCategory = nil
    }

    var totalCount: Int { service.exercises.count }
}
