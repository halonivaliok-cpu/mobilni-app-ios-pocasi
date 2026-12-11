import Foundation
import Observation

enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    var isLoaded: Bool {
        if case .loaded = self { return true }
        return false
    }
}

@Observable
final class WeatherStore {
    private let service: WeatherServicing

    var searchState: LoadState<[GeocodingResult]> = .idle

    var weatherStates: [String: LoadState<CurrentWeather>] = [:]

    var forecastStates: [String: LoadState<[ForecastDay]>] = [:]

    init(service: WeatherServicing) {
        self.service = service
    }

    @MainActor
    func search(_ query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            searchState = .idle
            return
        }

        searchState = .loading
        do {
            let results = try await service.searchCities(name: trimmed)
            searchState = .loaded(results)
        } catch {
            if Self.isCancellation(error) {
                searchState = .idle
                return
            }
            searchState = .failed("Hledání se nepodařilo. " + Self.message(for: error))
        }
    }

    @MainActor
    func loadWeather(for city: FavoriteCity, force: Bool = false) async {
        let key = city.key
        if !force, let current = weatherStates[key], current.isLoaded || current.isLoading {
            return
        }

        weatherStates[key] = .loading
        do {
            let weather = try await service.currentWeather(latitude: city.latitude, longitude: city.longitude)
            weatherStates[key] = .loaded(weather)
        } catch {
            if Self.isCancellation(error) {
                weatherStates[key] = nil
                return
            }
            weatherStates[key] = .failed(Self.message(for: error))
        }
    }

    @MainActor
    func refreshAll(_ cities: [FavoriteCity]) async {
        for city in cities {
            forecastStates[city.key] = nil
            await loadWeather(for: city, force: true)
        }
    }

    @MainActor
    func loadForecast(for city: FavoriteCity, force: Bool = false) async {
        let key = city.key
        if !force, let current = forecastStates[key], current.isLoaded || current.isLoading {
            return
        }

        forecastStates[key] = .loading
        do {
            let days = try await service.dailyForecast(latitude: city.latitude, longitude: city.longitude)
            forecastStates[key] = .loaded(days)
        } catch {
            if Self.isCancellation(error) {
                forecastStates[key] = nil
                return
            }
            forecastStates[key] = .failed(Self.message(for: error))
        }
    }

    static func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as? URLError)?.code == .cancelled
    }

    static func message(for error: Error) -> String {
        if error is URLError {
            return "Zkontroluj připojení k internetu."
        }
        if let weatherError = error as? WeatherError {
            return weatherError.localizedDescription
        }
        if error is DecodingError {
            return "Odpověď serveru se nepodařilo přečíst."
        }
        return "Něco se pokazilo."
    }
}
