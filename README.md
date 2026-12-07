# Počasí s oblíbenými městy (AP9PT)

iOS aplikace v SwiftUI. Vyhledá město (Open-Meteo API, bez klíče), ukáže aktuální počasí
a předpověď na 7 dní a uloží oblíbená města do SwiftData, takže přežijí restart aplikace.

## Spuštění na Macu (Xcode 16+)

Soubor `WeatherFavorites.xcodeproj` je v repozitáři hotový.

1. Otevři `WeatherFavorites.xcodeproj`.
2. Nahoře vyber simulátor (např. iPhone 16) a stiskni **Cmd+R**.
3. Testy spustíš přes **Cmd+U** (unit testy i UI testy, které aplikaci samy proklikají).

Pokud `.xcodeproj` chybí: `brew install xcodegen && xcodegen generate`.

## Struktura

| Soubor | Role |
|---|---|
| `WeatherFavoritesApp.swift` | vstupní bod, SwiftData kontejner, sdílený `WeatherStore` |
| `Models/FavoriteCity.swift` | `@Model` - uložené oblíbené město |
| `Models/WeatherResponse.swift` | `Codable` struktury pro JSON z API |
| `Models/WeatherCondition.swift` | `enum` druhu počasí (text a ikona) |
| `Services/WeatherService.swift` | volání API (`async/await`, `throws`) |
| `Services/MockWeatherService.swift` | falešná služba pro testy |
| `Stores/WeatherStore.swift` | `@Observable` sdílený stav |
| `Views/…` | obrazovky: seznam, hledání, detail, karta počasí, předpověď |

## Automatické testy

- `WeatherFavoritesTests`: dekódování JSONu, převod kódu počasí, `WeatherStore`, SwiftData (včetně "restartu").
- `WeatherFavoritesUITests`: přidání města, restart aplikace, smazání, detail s předpovědí, chyba bez internetu.

## Bez Macu

Workflow `.github/workflows/ios.yml` na GitHubu projekt sestaví a spustí všechny testy v simulátoru.
Jako artefakty uloží log, screenshoty z UI testů, `.app` pro simulátor (Appetize.io)
a nepodepsané `.ipa` (instalace na iPad přes Sideloadly).
