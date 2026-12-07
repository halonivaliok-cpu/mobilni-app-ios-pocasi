import Foundation

/// Co umí služba, která dodává data o počasí.
/// Je to protokol, aby šla ve zkouškách nahradit falešnou službou bez internetu.
protocol WeatherServicing {
    func searchCities(name: String) async throws -> [GeocodingResult]
    func currentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather
    func dailyForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay]
}

/// Chyby, které služba umí vyhodit (`throws`).
enum WeatherError: LocalizedError {
    case invalidURL
    case badStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Neplatná adresa."
        case .badStatus(let code):
            return "Server vrátil chybu \(code)."
        }
    }
}

/// Skutečná služba: volá veřejné API Open-Meteo (nepotřebuje klíč ani registraci).
struct WeatherService: WeatherServicing {
    var session: URLSession = .shared

    func searchCities(name: String) async throws -> [GeocodingResult] {
        var components = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        components?.queryItems = [
            URLQueryItem(name: "name", value: name),
            URLQueryItem(name: "count", value: "8"),
            URLQueryItem(name: "language", value: "cs"),
            URLQueryItem(name: "format", value: "json")
        ]
        let data = try await fetch(components?.url)
        return try Self.decodeCities(from: data)
    }

    func currentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code,wind_speed_10m")
        ]
        let data = try await fetch(components?.url)
        return try Self.decodeWeather(from: data)
    }

    func dailyForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "7")
        ]
        let data = try await fetch(components?.url)
        return try Self.decodeForecast(from: data)
    }

    /// Stáhne data z adresy. `await` = počká na odpověď, aniž by zablokovalo aplikaci.
    private func fetch(_ url: URL?) async throws -> Data {
        guard let url else { throw WeatherError.invalidURL }
        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw WeatherError.badStatus(http.statusCode)
        }
        return data
    }

    /// JSON -> pole měst. Je `static` a bez sítě, aby šlo snadno otestovat.
    static func decodeCities(from data: Data) throws -> [GeocodingResult] {
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        return response.results ?? []
    }

    /// JSON -> aktuální počasí.
    static func decodeWeather(from data: Data) throws -> CurrentWeather {
        try JSONDecoder().decode(WeatherResponse.self, from: data).current
    }

    /// JSON -> předpověď po dnech.
    static func decodeForecast(from data: Data) throws -> [ForecastDay] {
        try JSONDecoder().decode(ForecastResponse.self, from: data).daily.days
    }
}
