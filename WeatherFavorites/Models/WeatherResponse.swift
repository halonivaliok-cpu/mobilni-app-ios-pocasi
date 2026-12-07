import Foundation

// Struktury, do kterých `JSONDecoder` převede odpověď z API (proto `Codable`).
// Názvy vlastností musí odpovídat klíčům v JSONu, jinak se použije `CodingKeys`.

/// Odpověď vyhledávání měst: {"results": [ ... ]}.
/// Když API nic nenajde, klíč "results" v JSONu vůbec není, proto je pole volitelné (`?`).
struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
}

/// Jedno nalezené město.
struct GeocodingResult: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let country: String?
    let admin1: String?
    let latitude: Double
    let longitude: Double

    /// Podtitulek do seznamu, např. "Zlínský kraj, Česko".
    var subtitle: String {
        [admin1, country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}

/// Odpověď s počasím: {"current": { ... }}.
struct WeatherResponse: Codable {
    let current: CurrentWeather
}

/// Aktuální počasí. V JSONu se klíče jmenují jinak (`temperature_2m`), proto `CodingKeys`.
struct CurrentWeather: Codable, Equatable {
    let temperature: Double
    let weatherCode: Int
    let windSpeed: Double

    enum CodingKeys: String, CodingKey {
        case temperature = "temperature_2m"
        case weatherCode = "weather_code"
        case windSpeed = "wind_speed_10m"
    }
}

/// Odpověď s předpovědí: {"daily": { ... }}.
struct ForecastResponse: Codable {
    let daily: DailyForecast
}

/// API posílá předpověď jako čtyři samostatná pole: na stejné pozici je vždy stejný den.
struct DailyForecast: Codable {
    let time: [String]
    let weatherCode: [Int]
    let temperatureMax: [Double]
    let temperatureMin: [Double]

    enum CodingKeys: String, CodingKey {
        case time
        case weatherCode = "weather_code"
        case temperatureMax = "temperature_2m_max"
        case temperatureMin = "temperature_2m_min"
    }

    /// Ze čtyř polí složí jedno pole dnů, se kterým se na obrazovce lépe pracuje.
    var days: [ForecastDay] {
        let count = min(time.count, weatherCode.count, temperatureMax.count, temperatureMin.count)
        return (0..<count).map { index in
            ForecastDay(
                date: time[index],
                weatherCode: weatherCode[index],
                maxTemperature: temperatureMax[index],
                minTemperature: temperatureMin[index]
            )
        }
    }
}

/// Jeden den předpovědi.
struct ForecastDay: Identifiable, Equatable {
    let date: String // např. "2026-12-07"
    let weatherCode: Int
    let maxTemperature: Double
    let minTemperature: Double

    var id: String { date }

    /// Datum česky, např. "pondělí 7. 12.". Když se text nepodaří přečíst, vrátí ho beze změny.
    var title: String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let parsed = parser.date(from: date) else { return date }
        return parsed.formatted(
            .dateTime.weekday(.wide).day().month(.defaultDigits)
                .locale(Locale(identifier: "cs_CZ"))
        )
    }
}
