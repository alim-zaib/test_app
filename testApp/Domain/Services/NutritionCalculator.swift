import Foundation

enum NutritionCalculator {
    static func totals(for entries: [FoodEntry]) -> MacroTotals {
        entries.reduce(.zero) { partial, entry in
            partial + entry.nutrition
        }
    }

    static func remaining(goals: NutritionGoals, totals: MacroTotals) -> MacroTotals {
        goals.asTotals - totals
    }
}
