import Foundation

struct NutritionGoals: Codable, Equatable, Sendable {
    var calories: Int
    var proteinGrams: Int
    var carbsGrams: Int
    var fatGrams: Int

    static let `default` = NutritionGoals(calories: 2000, proteinGrams: 150, carbsGrams: 250, fatGrams: 70)

    var isValid: Bool {
        calories > 0 && proteinGrams >= 0 && carbsGrams >= 0 && fatGrams >= 0
    }

    var asTotals: MacroTotals {
        MacroTotals(calories: calories, proteinGrams: proteinGrams, carbsGrams: carbsGrams, fatGrams: fatGrams)
    }
}
