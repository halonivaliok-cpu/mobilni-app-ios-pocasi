import XCTest
@testable import WeatherFavorites

final class WeatherConditionTests: XCTestCase {
    func testKnownCodes() {
        XCTAssertEqual(WeatherCondition(code: 0), .clear)
        XCTAssertEqual(WeatherCondition(code: 2), .cloudy)
        XCTAssertEqual(WeatherCondition(code: 45), .fog)
        XCTAssertEqual(WeatherCondition(code: 53), .drizzle)
        XCTAssertEqual(WeatherCondition(code: 63), .rain)
        XCTAssertEqual(WeatherCondition(code: 73), .snow)
        XCTAssertEqual(WeatherCondition(code: 95), .thunderstorm)
    }

    func testUnknownCodeFallsBackToUnknown() {
        XCTAssertEqual(WeatherCondition(code: 12345), .unknown)
        XCTAssertEqual(WeatherCondition(code: -1), .unknown)
    }

    func testEveryConditionHasTextAndSymbol() {
        let all: [WeatherCondition] = [.clear, .cloudy, .fog, .drizzle, .rain, .snow, .thunderstorm, .unknown]
        for condition in all {
            XCTAssertFalse(condition.title.isEmpty)
            XCTAssertFalse(condition.symbolName.isEmpty)
        }
    }
}
