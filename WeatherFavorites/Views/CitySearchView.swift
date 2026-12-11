import SwiftUI
import SwiftData

struct CitySearchView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WeatherStore.self) private var store

    @Query private var favorites: [FavoriteCity]

    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("Název města", text: $query)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit { search() }
                        .accessibilityIdentifier("searchField")

                    Button("Hledat") {
                        search()
                    }
                    .accessibilityIdentifier("searchButton")
                }

                Section("Výsledky") {
                    results
                }
            }
            .navigationTitle("Přidat město")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Zavřít") { dismiss() }
                }
            }
            .onAppear {
                store.searchState = .idle
            }
        }
    }

    @ViewBuilder
    private var results: some View {
        switch store.searchState {
        case .idle:
            Text("Zadej název města a klepni na Hledat.")
                .foregroundStyle(.secondary)
        case .loading:
            ProgressView()
        case .loaded(let found):
            if found.isEmpty {
                Text("Nic jsme nenašli.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(found) { result in
                    resultRow(result)
                }
            }
        case .failed(let message):
            Text(message)
                .foregroundStyle(.red)
                .accessibilityIdentifier("searchError")
        }
    }

    private func resultRow(_ result: GeocodingResult) -> some View {
        let alreadyAdded = isFavorite(result)
        return Button {
            add(result)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.name)
                        .font(.headline)
                    Text(result.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if alreadyAdded {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(alreadyAdded)
        .accessibilityIdentifier("result-\(result.id)")
    }

    private func search() {
        Task {
            await store.search(query)
        }
    }

    private func isFavorite(_ result: GeocodingResult) -> Bool {
        favorites.contains { $0.latitude == result.latitude && $0.longitude == result.longitude }
    }

    private func add(_ result: GeocodingResult) {
        let city = FavoriteCity(
            name: result.name,
            country: result.country ?? "",
            latitude: result.latitude,
            longitude: result.longitude
        )
        modelContext.insert(city)
        try? modelContext.save()
        dismiss()
    }
}
