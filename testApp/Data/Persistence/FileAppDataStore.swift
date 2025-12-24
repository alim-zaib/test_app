import Foundation

actor FileAppDataStore: AppDataStore {
    private let goalsURL: URL
    private let entriesURL: URL

    init(baseDirectory: URL? = nil) {
        let dir = baseDirectory ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.goalsURL = dir.appendingPathComponent("goals.json")
        self.entriesURL = dir.appendingPathComponent("entries.json")
    }

    func loadGoals() async throws -> NutritionGoals? {
        guard FileManager.default.fileExists(atPath: goalsURL.path) else { return nil }
        let data = try Data(contentsOf: goalsURL)
        let decoder = JSONCoding.makeDecoder()
        return try decoder.decode(NutritionGoals.self, from: data)
    }

    func saveGoals(_ goals: NutritionGoals) async throws {
        let encoder = JSONCoding.makeEncoder()
        let data = try encoder.encode(goals)
        try data.write(to: goalsURL, options: [.atomic])
    }

    func loadEntries() async throws -> [FoodEntry] {
        guard FileManager.default.fileExists(atPath: entriesURL.path) else { return [] }
        let data = try Data(contentsOf: entriesURL)
        let decoder = JSONCoding.makeDecoder()
        return try decoder.decode([FoodEntry].self, from: data)
    }

    func saveEntries(_ entries: [FoodEntry]) async throws {
        let encoder = JSONCoding.makeEncoder()
        let data = try encoder.encode(entries)
        try data.write(to: entriesURL, options: [.atomic])
    }
}
