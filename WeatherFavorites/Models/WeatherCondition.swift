import Foundation

/// Druh počasí. API vrací číselný kód (WMO), my ho převedeme na `enum`,
/// ze kterého jde získat český popis a ikonu.
enum WeatherCondition {
    case clear
    case cloudy
    case fog
    case drizzle
    case rain
    case snow
    case thunderstorm
    case unknown

    init(code: Int) {
        switch code {
        case 0:
            self = .clear
        case 1, 2, 3:
            self = .cloudy
        case 45, 48:
            self = .fog
        case 51, 53, 55, 56, 57:
            self = .drizzle
        case 61, 63, 65, 66, 67, 80, 81, 82:
            self = .rain
        case 71, 73, 75, 77, 85, 86:
            self = .snow
        case 95, 96, 99:
            self = .thunderstorm
        default:
            self = .unknown
        }
    }

    /// Český popis. `switch` nad `enum` musí pokrýt všechny případy, jinak se projekt nepřeloží.
    var title: String {
        switch self {
        case .clear: return "Jasno"
        case .cloudy: return "Oblačno"
        case .fog: return "Mlha"
        case .drizzle: return "Mrholení"
        case .rain: return "Déšť"
        case .snow: return "Sněžení"
        case .thunderstorm: return "Bouřka"
        case .unknown: return "Neznámé počasí"
        }
    }

    /// Název ikony ze sady SF Symbols (je součástí iOS, nemusí se přidávat do Assets).
    var symbolName: String {
        switch self {
        case .clear: return "sun.max.fill"
        case .cloudy: return "cloud.sun.fill"
        case .fog: return "cloud.fog.fill"
        case .drizzle: return "cloud.drizzle.fill"
        case .rain: return "cloud.rain.fill"
        case .snow: return "cloud.snow.fill"
        case .thunderstorm: return "cloud.bolt.rain.fill"
        case .unknown: return "questionmark.circle"
        }
    }
}

extension CurrentWeather {
    var condition: WeatherCondition {
        WeatherCondition(code: weatherCode)
    }
}

extension ForecastDay {
    var condition: WeatherCondition {
        WeatherCondition(code: weatherCode)
    }
}
