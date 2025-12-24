import Foundation

struct MacroTotals: Codable, Equatable, Sendable {
    var calories: Int
    var proteinGrams: Int
    var carbsGrams: Int
    var fatGrams: Int

    static let zero = MacroTotals(calories: 0, proteinGrams: 0, carbsGrams: 0, fatGrams: 0)

    static func - (lhs: MacroTotals, rhs: MacroTotals) -> MacroTotals {
        MacroTotals(
            calories: lhs.calories - rhs.calories,
            proteinGrams: lhs.proteinGrams - rhs.proteinGrams,
            carbsGrams: lhs.carbsGrams - rhs.carbsGrams,
            fatGrams: lhs.fatGrams - rhs.fatGrams
        )
    }

    static func + (lhs: MacroTotals, rhs: MacroTotals) -> MacroTotals {
        MacroTotals(
            calories: lhs.calories + rhs.calories,
            proteinGrams: lhs.proteinGrams + rhs.proteinGrams,
            carbsGrams: lhs.carbsGrams + rhs.carbsGrams,
            fatGrams: lhs.fatGrams + rhs.fatGrams
        )
    }
}
