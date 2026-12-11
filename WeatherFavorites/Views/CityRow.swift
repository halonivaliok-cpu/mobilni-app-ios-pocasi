import SwiftUI

struct CityRow: View {
    let city: FavoriteCity
    @Environment(WeatherStore.self) private var store

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(city.name)
                    .font(.headline)
                Text(city.country)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            temperature
        }
        .task {
            await store.loadWeather(for: city)
        }
    }

    @ViewBuilder
    private var temperature: some View {
        switch store.weatherStates[city.key] ?? .idle {
        case .idle, .loading:
            ProgressView()
        case .loaded(let weather):
            HStack(spacing: 6) {
                Image(systemName: weather.condition.symbolName)
                    .symbolRenderingMode(.multicolor)
                Text("\(Int(weather.temperature.rounded())) °C")
                    .font(.title3)
            }
        case .failed:
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(.orange)
        }
    }
}
