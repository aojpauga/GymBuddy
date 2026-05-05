import Foundation

private struct ProgramWeeksPatch: Codable {
    let programId: String
    let weeks: [ProgramWeek]
}

class ProgramService {
    static let shared = ProgramService()

    private(set) var programs: [PrebuiltProgram] = []

    private init() {
        programs = loadAll()
    }

    private func loadAll() -> [PrebuiltProgram] {
        var base = loadPrograms(from: ["LeanProgram"])
        applyPatches(to: &base, from: ["LeanProgramWeeks5to12"])
        return base
    }

    private func loadPrograms(from files: [String]) -> [PrebuiltProgram] {
        files.compactMap { name in
            guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
                  let data = try? Data(contentsOf: url) else {
                assertionFailure("Missing bundle resource: \(name).json")
                return nil
            }
            return try? JSONDecoder().decode(PrebuiltProgram.self, from: data)
        }
    }

    private func applyPatches(to programs: inout [PrebuiltProgram], from files: [String]) {
        for name in files {
            guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
                  let data = try? Data(contentsOf: url),
                  let patch = try? JSONDecoder().decode(ProgramWeeksPatch.self, from: data),
                  let idx = programs.firstIndex(where: { $0.id == patch.programId }) else { continue }
            programs[idx] = programs[idx].appending(weeks: patch.weeks)
        }
    }

    func program(id: String) -> PrebuiltProgram? {
        programs.first { $0.id == id }
    }
}

private extension PrebuiltProgram {
    func appending(weeks: [ProgramWeek]) -> PrebuiltProgram {
        PrebuiltProgram(
            id: id, name: name, subtitle: subtitle, goal: goal,
            durationWeeks: durationWeeks, daysPerWeek: daysPerWeek,
            difficulty: difficulty, description: description,
            weeks: self.weeks + weeks,
            warmupLibrary: warmupLibrary,
            mobilityLibrary: mobilityLibrary
        )
    }
}
