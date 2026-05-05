import Foundation

class ProgramService {
    static let shared = ProgramService()

    private(set) var programs: [PrebuiltProgram] = []

    private init() {
        programs = loadAll()
    }

    private func loadAll() -> [PrebuiltProgram] {
        let files = ["LeanProgram"]
        return files.compactMap { name in
            guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
                  let data = try? Data(contentsOf: url) else {
                assertionFailure("Missing bundle resource: \(name).json")
                return nil
            }
            return try? JSONDecoder().decode(PrebuiltProgram.self, from: data)
        }
    }

    func program(id: String) -> PrebuiltProgram? {
        programs.first { $0.id == id }
    }
}
