import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel: SettingsViewModel
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case calories, protein, carbs, fat
    }

    init(store: any AppDataStore) {
        _viewModel = StateObject(wrappedValue: SettingsViewModel(store: store))
    }

    var body: some View {
        Form {
            Section("Daily goals") {
                TextField("Calories", text: $viewModel.caloriesText)
                    .numberPadIfAvailable()
                    .focused($focusedField, equals: Field.calories)

                TextField("Protein (g)", text: $viewModel.proteinText)
                    .numberPadIfAvailable()
                    .focused($focusedField, equals: Field.protein)

                TextField("Carbs (g)", text: $viewModel.carbsText)
                    .numberPadIfAvailable()
                    .focused($focusedField, equals: Field.carbs)

                TextField("Fat (g)", text: $viewModel.fatText)
                    .numberPadIfAvailable()
                    .focused($focusedField, equals: Field.fat)
            }

            Section {
                Button("Save") {
                    focusedField = nil
                    Task { await viewModel.save() }
                }
                .disabled(!viewModel.canSave)

                Button("Reset to default") {
                    viewModel.resetToDefault()
                }
            }

            if let msg = viewModel.errorMessage {
                Section {
                    Text(msg).foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Settings")
        .task { await viewModel.load() }
        .alert("Saved", isPresented: $viewModel.showSavedAlert) {
        Button("OK", role: .cancel) { }
        }
    }
}
