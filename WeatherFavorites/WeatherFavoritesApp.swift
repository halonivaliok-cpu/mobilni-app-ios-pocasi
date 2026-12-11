import SwiftUI
import SwiftData

@main
struct WeatherFavoritesApp: App {
    @State private var store = WeatherStore(service: AppConfig.makeService())

    var body: some Scene {
        WindowGroup {
            FavoritesView()
                .environment(store)
        }
        .modelContainer(for: FavoriteCity.self)
    }
}
