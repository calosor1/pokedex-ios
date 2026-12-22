# Pokédex for iOS

[![iOS tests](https://github.com/calosor1/pokedex-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/calosor1/pokedex-ios/actions/workflows/ci.yml)

A native, English-language Pokédex built with SwiftUI, SwiftData, and AVFoundation.
Browse the original 151 Pokémon, explore their evolution families, and discover
Pokémon by scanning QR codes.

The layouts retain my original coursework design, with English text and data.
This portfolio project rebuilds the app with feature-based
modules, typed API models, automated tests, and a focused commit history.

## Screenshots

Captured from the running app in an iPhone 16 Plus simulator.

<table>
  <tr>
    <td align="center"><b>Catalog</b><br><img src="docs/screenshots/catalog.png" width="230" alt="Searchable Pokémon catalog"></td>
    <td align="center"><b>Details</b><br><img src="docs/screenshots/details.png" width="230" alt="Pokémon information and weaknesses"></td>
    <td align="center"><b>Evolutions</b><br><img src="docs/screenshots/evolutions.png" width="230" alt="Psyduck and Golduck evolution cards"></td>
  </tr>
  <tr>
    <td align="center"><b>Statistics</b><br><img src="docs/screenshots/statistics.png" width="230" alt="Base statistics and type defenses"></td>
    <td align="center"><b>QR discovery</b><br><img src="docs/screenshots/scanner.png" width="230" alt="Charmander discovered from a Pokémon QR link"></td>
    <td align="center"><b>Welcome</b><br><img src="docs/screenshots/login.png" width="230" alt="Optional school login and guest browsing"></td>
  </tr>
  <tr>
    <td align="center"><b>Type filters</b><br><img src="docs/screenshots/filters.png" width="230" alt="Type filter grid"></td>
    <td align="center"><b>QR discovery before scanning</b><br><img src="docs/screenshots/scanner-empty.png" width="230" alt="Who's that Pokémon scanner screen"></td>
  </tr>
</table>

## Features

- Search the first-generation catalog by English name or Pokédex number.
- Combine type filters, favorites, and ascending or descending ID order.
- Save favorites locally and browse the cached catalog without a connection.
- View species information, measurements, weaknesses, base stats, and type defenses.
- Explore complete evolution families, including branches and later-generation stages.
- Scan course QR codes with camera permission handling, torch controls, and scan feedback.
- Look up a Pokémon QR URL manually, including in the simulator.
- Use optional school authentication or enter the public catalog as a guest.

## Run locally

Requires **Xcode 16.4+** and **iOS 18+**. No package installation or API key is needed.

```sh
git clone https://github.com/calosor1/pokedex-ios.git
cd pokedex-ios
open Pokedex.xcodeproj
```

Select the shared **Pokedex** scheme and an iPhone simulator, then run. Tap
**Explore as a guest** to use the public catalog. To deploy to an iPhone,
choose your development team in Signing & Capabilities.

## Architecture

SwiftUI views use Observation-based feature models. A repository coordinates the
school API and public fallback; the data layer maps both providers into shared
models. SwiftData stores the catalog and local favorites. Views share the same
Pokémon card, artwork loader, and type badges.

```text
Pokedex/
├── App/                 App entry point and navigation
├── Core/                Typed models and injectable HTTP client
├── Data/                API adapters, repository, SwiftData persistence
├── Features/
│   ├── Authentication/
│   ├── Catalog/
│   ├── Details/
│   └── Scanner/
├── Shared/              Reusable UI components
└── Resources/           Asset catalog
PokedexTests/            Isolated tests and recorded API fixtures
Scripts/                 Test, icon, and screenshot tools
```

## Tests

Run **Product → Test** in Xcode, or:

```sh
Scripts/test.sh
```

The suite uses stubbed HTTP responses and in-memory SwiftData, so tests run
without live API access. Coverage includes API fallback and retries, evolution
order and branches, search/filter combinations, favorite preservation, QR URL
validation and redirects, and authentication responses. GitHub Actions runs the
same script on pushes and pull requests.

For screenshot instructions and physical-device checks, see
[Testing and screenshots](docs/TESTING.md).

## Data sources and limits

The original [school API](https://mapi.cegeplabs.qc.ca/pokedex/v2/pokemons?limit=151&lang=fr)
is tried first. Requests fall back to [TyraDex](https://tyradex.app/) when that
service is unavailable. TyraDex supplies English names, statistics, and evolution families.
[PokeAPI](https://pokeapi.co/) supplies English species names and classic Pokédex
descriptions when the school API is unavailable. If descriptions cannot be loaded,
the remaining Pokémon data is still available.
Artwork loads from [Pokémon.com](https://www.pokemon.com/).

The catalog cache lasts 24 hours. Cached entries remain visible when refreshing
fails; detail data and uncached artwork still require a connection. Favorites
remain on the device and are preserved when the catalog refreshes. They do not
sync to the school account. Login credentials are never stored.

QR lookup accepts HTTPS course Pokémon URLs and `qrto.org` redirects to those
URLs. Shortened links require the redirect and destination services to respond.
A physical iPhone is needed to test camera scanning end to end.

## Credits and license

Created by [Alexandre Caisse](https://github.com/calosor1), based on my
[original coursework](https://github.com/codewithjordy/a2025-pokedex-calosor2).
Application source is available under the [MIT license](LICENSE).

Pokémon names, artwork, and branding belong to their respective owners, including
Nintendo, Creatures, and GAME FREAK. Pokémon artwork, branding, and inherited type
icons are third-party assets and are excluded from the source-code license.
This educational fan project is not affiliated with The Pokémon Company.
