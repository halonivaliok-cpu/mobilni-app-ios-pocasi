import XCTest
import SwiftData
@testable import WeatherFavorites

@MainActor
final class PersistenceTests: XCTestCase {
    private func makeCity() -> FavoriteCity {
        FavoriteCity(name: "Zlín", country: "Česko", latitude: 49.2265, longitude: 17.6706)
    }

    func testInsertAndDeleteInMemory() throws {
        let container = try ModelContainer(
            for: FavoriteCity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = container.mainContext

        context.insert(makeCity())
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<FavoriteCity>()), 1)

        let stored = try context.fetch(FetchDescriptor<FavoriteCity>())
        context.delete(stored[0])
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<FavoriteCity>()), 0)
    }

    func testDataSurvivesNewContainerOnSameFile() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(UUID().uuidString).store")

        do {
            let container = try ModelContainer(
                for: FavoriteCity.self,
                configurations: ModelConfiguration(url: url)
            )
            container.mainContext.insert(makeCity())
            try container.mainContext.save()
        }

        let reopened = try ModelContainer(
            for: FavoriteCity.self,
            configurations: ModelConfiguration(url: url)
        )
        let cities = try reopened.mainContext.fetch(FetchDescriptor<FavoriteCity>())

        XCTAssertEqual(cities.count, 1)
        XCTAssertEqual(cities.first?.name, "Zlín")
    }

    func testKeyIsBuiltFromCoordinates() {
        let city = FavoriteCity(name: "A", country: "B", latitude: 1.5, longitude: 2.5)
        XCTAssertEqual(city.key, "1.5,2.5")
    }
}
