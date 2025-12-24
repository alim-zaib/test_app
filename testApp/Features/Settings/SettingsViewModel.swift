import SwiftUI
import Combine

final class SettingsViewModel: ObservableObject {
    @Published var caloriesText: String = "" { didSet { updateCanSave() } }
    @Published var proteinText: String = "" { didSet { updateCanSave() } }
    @Published var carbsText: String = "" { didSet { updateCanSave() } }
    @Published var fatText: String = "" { didSet { updateCanSave() } }

    @Published var errorMessage: String?
    @Published private(set) var isLoading: Bool = false { didSet { updateCanSave() } }
    @Published private(set) var isSaving: Bool = false { didSet { updateCanSave() } }
    @Published var showSavedAlert: Bool = false

    @Published private(set) var canSave: Bool = false

    private let store: any AppDataStore

    init(store: any AppDataStore) {
        self.store = store
    }

    @MainActor
    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let goals = (try await store.loadGoals()) ?? .default
            apply(goals: goals)
        } catch {
            errorMessage = "Could not load settings."
            apply(goals: .default)
        }

        updateCanSave()
    }

    @MainActor
    func save() async {
        errorMessage = nil
        showSavedAlert = false

        guard let goals = parsedGoals else {
            errorMessage = "Enter valid numbers. Calories must be greater than 0."
            return
        }

        isSaving = true
        defer { isSaving = false }

        do {
            try await store.saveGoals(goals)
            NotificationCenter.default.post(name: .goalsDidChange, object: nil)
            showSavedAlert = true
        } catch {
            errorMessage = "Could not save goals."
        }

        updateCanSave()
    }

    func resetToDefault() {
        apply(goals: .default)
        updateCanSave()
    }

    private var parsedGoals: NutritionGoals? {
        func parseInt(_ s: String) -> Int? {
            let cleaned = s
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .filter { $0.isNumber }
            return cleaned.isEmpty ? nil : Int(cleaned)
        }

        guard
            let calories = parseInt(caloriesText),
            let protein = parseInt(proteinText),
            let carbs = parseInt(carbsText),
            let fat = parseInt(fatText)
        else { return nil }

        let goals = NutritionGoals(calories: calories, proteinGrams: protein, carbsGrams: carbs, fatGrams: fat)
        return goals.isValid ? goals : nil
    }

    private func updateCanSave() {
        canSave = (parsedGoals != nil) && !isSaving
    }

    private func apply(goals: NutritionGoals) {
        caloriesText = String(goals.calories)
        proteinText = String(goals.proteinGrams)
        carbsText = String(goals.carbsGrams)
        fatText = String(goals.fatGrams)
    }
}
