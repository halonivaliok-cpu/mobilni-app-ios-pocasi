import Foundation

struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
}

struct GeocodingResult: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let country: String?
    let admin1: String?
    let latitude: Double
    let longitude: Double

    var subtitle: String {
        [admin1, country]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}

struct WeatherResponse: Codable {
    let current: CurrentWeather
}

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

struct ForecastResponse: Codable {
    let daily: DailyForecast
}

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

struct ForecastDay: Identifiable, Equatable {
    let date: String
    let weatherCode: Int
    let maxTemperature: Double
    let minTemperature: Double

    var id: String { date }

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
