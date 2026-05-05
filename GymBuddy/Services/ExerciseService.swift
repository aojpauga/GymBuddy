import Foundation

class ExerciseService {
    static let shared = ExerciseService()

    private(set) var exercises: [Exercise] = []

    private init() {
        loadExercises()
    }

    private func loadExercises() {
        guard let url = Bundle.main.url(forResource: "Exercises", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("ExerciseService: Failed to locate Exercises.json in bundle")
            return
        }
        do {
            exercises = try JSONDecoder().decode([Exercise].self, from: data)
        } catch {
            print("ExerciseService: Failed to decode Exercises.json — \(error)")
        }
    }

    // MARK: - Filtering helpers used by the program generator

    func exercises(for muscleGroup: MuscleGroup) -> [Exercise] {
        exercises.filter { $0.primaryMuscles.contains(muscleGroup) }
    }

    func exercises(forSplit split: SplitCategory) -> [Exercise] {
        exercises.filter { exercise in
            exercise.primaryMuscles.contains(where: { $0.splitCategory == split })
        }
    }

    func exercises(equipment: Equipment) -> [Exercise] {
        exercises.filter { $0.equipment == equipment }
    }

    func exercises(availableEquipment: Set<Equipment>) -> [Exercise] {
        exercises.filter { availableEquipment.contains($0.equipment) }
    }

    func exercises(difficulty: Difficulty) -> [Exercise] {
        exercises.filter { $0.difficulty == difficulty }
    }

    func exercises(upToDifficulty difficulty: Difficulty) -> [Exercise] {
        let allowed: Set<Difficulty> = {
            switch difficulty {
            case .beginner: return [.beginner]
            case .intermediate: return [.beginner, .intermediate]
            case .advanced: return [.beginner, .intermediate, .advanced]
            }
        }()
        return exercises.filter { allowed.contains($0.difficulty) }
    }

    func exercises(category: ExerciseCategory) -> [Exercise] {
        exercises.filter { $0.category == category }
    }

    func search(_ query: String) -> [Exercise] {
        guard !query.isEmpty else { return exercises }
        let q = query.lowercased()
        return exercises.filter {
            $0.name.lowercased().contains(q) ||
            $0.primaryMuscles.contains(where: { $0.rawValue.contains(q) }) ||
            $0.secondaryMuscles.contains(where: { $0.rawValue.contains(q) }) ||
            $0.equipment.rawValue.contains(q)
        }
    }

    func exercise(id: String) -> Exercise? {
        exercises.first { $0.id == id }
    }
}
