import Foundation

/// Falešná služba bez internetu. Používá se v testech a v náhledech (#Preview).
struct MockWeatherService: WeatherServicing {
    var shouldFail = false

    func searchCities(name: String) async throws -> [GeocodingResult] {
        if shouldFail { throw URLError(.notConnectedToInternet) }
        return [
            GeocodingResult(
                id: 1,
                name: "Zlín",
                country: "Česko",
                admin1: "Zlínský kraj",
                latitude: 49.2265,
                longitude: 17.6706
            )
        ]
    }

    func currentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        if shouldFail { throw URLError(.notConnectedToInternet) }
        return CurrentWeather(temperature: 12.5, weatherCode: 3, windSpeed: 10)
    }

    func dailyForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        if shouldFail { throw URLError(.notConnectedToInternet) }
        return (7...13).map { day in
            ForecastDay(
                date: String(format: "2026-12-%02d", day),
                weatherCode: day.isMultiple(of: 2) ? 61 : 3,
                maxTemperature: Double(day - 5),
                minTemperature: Double(day - 12)
            )
        }
    }
}
