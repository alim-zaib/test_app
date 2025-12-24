import Foundation

protocol AppDataStore: Sendable {
    func loadGoals() async throws -> NutritionGoals?
    func saveGoals(_ goals: NutritionGoals) async throws

    func loadEntries() async throws -> [FoodEntry]
    func saveEntries(_ entries: [FoodEntry]) async throws
}

extension AppDataStore {
    func loadEntries(for date: Date, calendar: Calendar = .current) async throws -> [FoodEntry] {
        let all = try await loadEntries()
        let bounds = date.dayBounds(calendar: calendar)
        return all.filter { $0.timestamp >= bounds.start && $0.timestamp < bounds.end }
    }
}
