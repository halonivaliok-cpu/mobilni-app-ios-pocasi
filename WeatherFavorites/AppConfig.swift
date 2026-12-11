import Foundation

enum AppConfig {
    private static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static var isUITesting: Bool { arguments.contains("-uitesting") }

    static var simulateOffline: Bool { arguments.contains("-simulateOffline") }

    static var shouldResetData: Bool { arguments.contains("-resetData") }

    static func makeService() -> WeatherServicing {
        if isUITesting {
            return MockWeatherService(shouldFail: simulateOffline)
        }
        return WeatherService()
    }
}
