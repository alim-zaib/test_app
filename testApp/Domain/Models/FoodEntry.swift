import Foundation

struct FoodEntry: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var name: String
    var serving: String
    var nutrition: MacroTotals
    var timestamp: Date

    init(
        id: UUID = UUID(),
        name: String,
        serving: String,
        nutrition: MacroTotals,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.serving = serving
        self.nutrition = nutrition
        self.timestamp = timestamp
    }
}
