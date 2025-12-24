import SwiftUI

struct TodayView: View {
    @StateObject private var viewModel: TodayViewModel
    @State private var showingAddEntry = false

    init(store: any AppDataStore) {
        _viewModel = StateObject(wrappedValue: TodayViewModel(store: store))
    }

    var body: some View {
        List {
            Section {
                DatePicker("Date", selection: $viewModel.selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
            }

            Section("Summary") {
                if let goals = viewModel.goals {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Goals: \(goals.calories) kcal • P \(goals.proteinGrams) g • C \(goals.carbsGrams) g • F \(goals.fatGrams) g")
                        Text("Total: \(viewModel.totals.calories) kcal • P \(viewModel.totals.proteinGrams) g • C \(viewModel.totals.carbsGrams) g • F \(viewModel.totals.fatGrams) g")
                        Text("Remaining: \(viewModel.remaining.calories) kcal • P \(viewModel.remaining.proteinGrams) g • C \(viewModel.remaining.carbsGrams) g • F \(viewModel.remaining.fatGrams) g")
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No goals set. Configure goals in Settings.")
                        .foregroundStyle(.secondary)

                    Text("Total: \(viewModel.totals.calories) kcal • P \(viewModel.totals.proteinGrams) g • C \(viewModel.totals.carbsGrams) g • F \(viewModel.totals.fatGrams) g")
                }
            }

            Section("Entries") {
                if viewModel.entries.isEmpty {
                    Text("No entries yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.entries) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.name)
                                .font(.headline)

                            if !entry.serving.isEmpty {
                                Text(entry.serving)
                                    .foregroundStyle(.secondary)
                            }

                            Text("\(entry.nutrition.calories) kcal • P \(entry.nutrition.proteinGrams) g • C \(entry.nutrition.carbsGrams) g • F \(entry.nutrition.fatGrams) g")
                                .font(.subheadline)

                            Text(entry.timestamp.formatted(date: .omitted, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        Task { await viewModel.deleteEntries(at: offsets) }
                    }
                }
            }

            if let msg = viewModel.errorMessage {
                Section {
                    Text(msg).foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("Today")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddEntry = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddEntry) {
            FoodEntryEditorView(defaultDate: defaultEntryDate()) { entry in
                Task { await viewModel.addEntry(entry) }
            }
        }
        .task { await viewModel.load() }
        .onChange(of: viewModel.selectedDate) { _, _ in
            Task { await viewModel.load() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .goalsDidChange)) { _ in
            Task { await viewModel.load() }
        }
    }

    private func defaultEntryDate() -> Date {
        // If viewing today, default to now. Otherwise default to midday on the selected date.
        let cal = Calendar.current
        if cal.isDateInToday(viewModel.selectedDate) {
            return Date()
        }
        return cal.date(bySettingHour: 12, minute: 0, second: 0, of: viewModel.selectedDate) ?? viewModel.selectedDate
    }
}
