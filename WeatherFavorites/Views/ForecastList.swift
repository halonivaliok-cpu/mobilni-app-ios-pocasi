import SwiftUI

/// Karta s předpovědí na 7 dní: pro každý den datum, ikona a nejvyšší / nejnižší teplota.
struct ForecastList: View {
    let days: [ForecastDay]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Předpověď na 7 dní")
                .font(.headline)
                .accessibilityIdentifier("forecastTitle")

            // ForEach vytvoří jeden řádek pro každý den.
            ForEach(days) { day in
                HStack {
                    Text(day.title)
                    Spacer()
                    Image(systemName: day.condition.symbolName)
                        .symbolRenderingMode(.multicolor)
                    Text("\(Int(day.maxTemperature.rounded()))° / \(Int(day.minTemperature.rounded()))°")
                        .monospacedDigit()
                        .frame(width: 90, alignment: .trailing)
                }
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
    ForecastList(days: [
        ForecastDay(date: "2026-12-07", weatherCode: 3, maxTemperature: 2, minTemperature: -3),
        ForecastDay(date: "2026-12-08", weatherCode: 71, maxTemperature: 0, minTemperature: -4)
    ])
    .padding()
}
