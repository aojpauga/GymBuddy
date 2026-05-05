import Foundation

struct OneRMRecord: Codable, Identifiable {
    let id: String
    let liftKey: String
    let weightKg: Double
    let date: Date
}

struct VolumeRecord: Codable, Identifiable {
    let id: String
    let date: Date
    let muscleGroup: String
    let totalKg: Double
}
