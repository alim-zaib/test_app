import SwiftUI
import Combine

final class TodayViewModel: ObservableObject {
    @Published var selectedDate: Date = Date()
    @Published private(set) var goals: NutritionGoals?
    @Published private(set) var entries: [FoodEntry] = []
    @Published private(set) var totals: MacroTotals = .zero
    @Published private(set) var remaining: MacroTotals = .zero
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String?

    private let store: any AppDataStore
    private let calendar: Calendar

    init(store: any AppDataStore, calendar: Calendar = .current) {
        self.store = store
        self.calendar = calendar
    }

    @MainActor
    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let loadedGoals = try await store.loadGoals()
            let loadedEntries = try await store.loadEntries(for: selectedDate, calendar: calendar)

            goals = loadedGoals
            entries = loadedEntries.sorted(by: { $0.timestamp > $1.timestamp })

            recompute()
        } catch {
            errorMessage = "Something went wrong while loading your data."
        }
    }

    @MainActor
    func addEntry(_ entry: FoodEntry) async {
        errorMessage = nil
        do {
            var all = try await store.loadEntries()
            all.append(entry)
            try await store.saveEntries(all)
            await load()
        } catch {
            errorMessage = "Could not save that entry."
        }
    }

    @MainActor
    func deleteEntries(at offsets: IndexSet) async {
        errorMessage = nil
        do {
            let idsToDelete = offsets.map { entries[$0].id }
            var all = try await store.loadEntries()
            all.removeAll { idsToDelete.contains($0.id) }
            try await store.saveEntries(all)
            await load()
        } catch {
            errorMessage = "Could not delete that entry."
        }
    }

    private func recompute() {
        let t = NutritionCalculator.totals(for: entries)
        totals = t
        remaining = goals.map { NutritionCalculator.remaining(goals: $0, totals: t) } ?? .zero
    }
}
