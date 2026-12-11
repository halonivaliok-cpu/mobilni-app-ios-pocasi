import Foundation
import SwiftData

@Model
final class FavoriteCity {
    var name: String
    var country: String
    var latitude: Double
    var longitude: Double
    var addedAt: Date

    init(name: String, country: String, latitude: Double, longitude: Double, addedAt: Date = Date()) {
        self.name = name
        self.country = country
        self.latitude = latitude
        self.longitude = longitude
        self.addedAt = addedAt
    }

    var key: String {
        "\(latitude),\(longitude)"
    }
}
