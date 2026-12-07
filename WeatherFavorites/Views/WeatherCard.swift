import SwiftUI

/// Karta s počasím. Pořadí modifikátorů je důležité:
/// nejdřív `.padding()`, potom `.background(...)` (aby barva zasáhla i odsazení)
/// a až nakonec `.shadow(...)` (aby stín dostala celá karta).
struct WeatherCard: View {
    let weather: CurrentWeather

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: weather.condition.symbolName)
                .font(.system(size: 64))
                .symbolRenderingMode(.multicolor)

            Text("\(Int(weather.temperature.rounded())) °C")
                .font(.system(size: 48, weight: .bold))
                .accessibilityIdentifier("temperatureLabel")

            Text(weather.condition.title)
                .font(.title3)

            HStack {
                Text("Vítr")
                Spacer()
                Text("\(Int(weather.windSpeed.rounded())) km/h")
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        // compositingGroup: stín dostane karta jako celek, ne každý text zvlášť.
        .compositingGroup()
        .shadow(radius: 4)
    }
}

#Preview {
    WeatherCard(weather: CurrentWeather(temperature: 12.5, weatherCode: 3, windSpeed: 10))
        .padding()
}
