import SwiftUI

struct FoodEntryEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let defaultDate: Date
    let onSave: (FoodEntry) -> Void

    @State private var name: String = ""
    @State private var serving: String = ""

    @State private var caloriesText: String = ""
    @State private var proteinText: String = ""
    @State private var carbsText: String = ""
    @State private var fatText: String = ""

    @State private var timestamp: Date

    @State private var errorMessage: String?

    init(defaultDate: Date, onSave: @escaping (FoodEntry) -> Void) {
        self.defaultDate = defaultDate
        self.onSave = onSave
        _timestamp = State(initialValue: defaultDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Food") {
                    TextField("Name", text: $name)
                    TextField("Serving (e.g. 1 bowl, 200 g)", text: $serving)
                }

                Section("Nutrition") {
                    TextField("Calories", text: $caloriesText)
                        .keyboardType(.numberPad)

                    TextField("Protein (g)", text: $proteinText)
                        .keyboardType(.numberPad)

                    TextField("Carbs (g)", text: $carbsText)
                        .keyboardType(.numberPad)

                    TextField("Fat (g)", text: $fatText)
                        .keyboardType(.numberPad)
                }

                Section("Time") {
                    DatePicker("Logged at", selection: $timestamp)
                }

                if let msg = errorMessage {
                    Section {
                        Text(msg).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Add food")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveTapped() }
                }
            }
        }
    }

    private func saveTapped() {
        errorMessage = nil

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            errorMessage = "Enter a name."
            return
        }

        guard
            let calories = Int(caloriesText.trimmingCharacters(in: .whitespaces)),
            let protein = Int(proteinText.trimmingCharacters(in: .whitespaces)),
            let carbs = Int(carbsText.trimmingCharacters(in: .whitespaces)),
            let fat = Int(fatText.trimmingCharacters(in: .whitespaces))
        else {
            errorMessage = "Enter valid numbers for calories and macros."
            return
        }

        guard calories >= 0, protein >= 0, carbs >= 0, fat >= 0 else {
            errorMessage = "Values must be 0 or greater."
            return
        }

        let entry = FoodEntry(
            name: trimmedName,
            serving: serving.trimmingCharacters(in: .whitespacesAndNewlines),
            nutrition: MacroTotals(calories: calories, proteinGrams: protein, carbsGrams: carbs, fatGrams: fat),
            timestamp: timestamp
        )

        onSave(entry)
        dismiss()
    }
}
