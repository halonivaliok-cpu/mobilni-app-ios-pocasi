import XCTest
@testable import WeatherFavorites

/// Zkouší `WeatherStore` s falešnou službou (bez internetu).
@MainActor
final class WeatherStoreTests: XCTestCase {

    func testSearchLoadsResults() async {
        let store = WeatherStore(service: MockWeatherService())

        await store.search("Zlin")

        guard case .loaded(let cities) = store.searchState else {
            return XCTFail("Hledání mělo skončit stavem loaded")
        }
        XCTAssertEqual(cities.first?.name, "Zlín")
    }

    func testEmptyQueryDoesNothing() async {
        let store = WeatherStore(service: MockWeatherService())

        await store.search("   ")

        guard case .idle = store.searchState else {
            return XCTFail("Prázdný dotaz má nechat stav idle")
        }
    }

    func testSearchFailureGivesFailedState() async {
        let store = WeatherStore(service: MockWeatherService(shouldFail: true))

        await store.search("Zlin")

        guard case .failed(let message) = store.searchState else {
            return XCTFail("Hledání mělo skončit stavem failed")
        }
        XCTAssertFalse(message.isEmpty)
    }

    func testLoadWeatherStoresResultUnderCityKey() async {
        let store = WeatherStore(service: MockWeatherService())
        let city = FavoriteCity(name: "Zlín", country: "Česko", latitude: 49.2265, longitude: 17.6706)

        await store.loadWeather(for: city)

        guard case .loaded(let weather)? = store.weatherStates[city.key] else {
            return XCTFail("Počasí mělo být načtené")
        }
        XCTAssertEqual(weather.temperature, 12.5, accuracy: 0.001)
    }

    func testLoadWeatherFailureGivesFailedState() async {
        let store = WeatherStore(service: MockWeatherService(shouldFail: true))
        let city = FavoriteCity(name: "Zlín", country: "Česko", latitude: 49.2265, longitude: 17.6706)

        await store.loadWeather(for: city)

        guard case .failed? = store.weatherStates[city.key] else {
            return XCTFail("Načtení mělo skončit chybou")
        }
    }

    func testLoadForecastGivesSevenDays() async {
        let store = WeatherStore(service: MockWeatherService())
        let city = FavoriteCity(name: "Zlín", country: "Česko", latitude: 49.2265, longitude: 17.6706)

        await store.loadForecast(for: city)

        guard case .loaded(let days)? = store.forecastStates[city.key] else {
            return XCTFail("Předpověď měla být načtená")
        }
        XCTAssertEqual(days.count, 7)
    }

    func testLoadForecastFailureGivesFailedState() async {
        let store = WeatherStore(service: MockWeatherService(shouldFail: true))
        let city = FavoriteCity(name: "Zlín", country: "Česko", latitude: 49.2265, longitude: 17.6706)

        await store.loadForecast(for: city)

        guard case .failed? = store.forecastStates[city.key] else {
            return XCTFail("Načtení mělo skončit chybou")
        }
    }
}
