import SwiftUI

/// Detail města: velká karta s aktuálním počasím a předpověď na 7 dní.
struct CityDetailView: View {
    let city: FavoriteCity
    @Environment(WeatherStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(city.country)
                    .foregroundStyle(.secondary)
                content
                forecast
            }
            .padding()
        }
        .navigationTitle(city.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await store.loadWeather(for: city)
            await store.loadForecast(for: city)
        }
    }

    @ViewBuilder
    private var forecast: some View {
        switch store.forecastStates[city.key] ?? .idle {
        case .idle, .loading:
            ProgressView("Načítám předpověď…")
        case .loaded(let days):
            ForecastList(days: days)
        case .failed(let message):
            VStack(spacing: 12) {
                Text(message)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                Button("Načíst předpověď znovu") {
                    Task {
                        await store.loadForecast(for: city, force: true)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch store.weatherStates[city.key] ?? .idle {
        case .idle, .loading:
            ProgressView("Načítám počasí…")
        case .loaded(let weather):
            WeatherCard(weather: weather)
        case .failed(let message):
            VStack(spacing: 12) {
                Text(message)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                Button("Zkusit znovu") {
                    Task {
                        await store.loadWeather(for: city, force: true)
                    }
                }
            }
        }
    }
}
