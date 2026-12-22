# Testing and screenshots

## Automated checks

The shared `Pokedex` scheme includes the `PokedexTests` target. Run tests from
Xcode with Command-U or use `Scripts/test.sh` from the repository root. The script
chooses an installed iPhone simulator compatible with the selected Xcode SDK.

Optional overrides:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
SIMULATOR_ID=<simulator-uuid> \
Scripts/test.sh
```

Tests use a custom `URLProtocol`, recorded TyraDex responses, and in-memory
SwiftData. Fixtures contain only a subset of the live catalog; the app fetches
the complete catalog at runtime. Tests never send the sample login credentials
to the school server.

## Capture screenshots

Boot an iPhone simulator, then run:

```sh
Scripts/capture-screenshots.sh
```

The script builds Debug, installs the app, and saves eight PNGs in
`docs/screenshots/`: login, catalog, type filters, details, statistics, evolutions, and QR discovery
before and after a result.
Screenshots use real network data. Increase `SCREENSHOT_WAIT_SECONDS` if the
connection is slow, and inspect the resulting images before publishing them.
`SIMULATOR_ID` selects a specific booted simulator; `DERIVED_DATA_PATH` selects
the build directory.

Debug launch routes are provided for repeatable captures:

```sh
xcrun simctl launch --terminate-running-process booted com.calosor1.pokedex \
  --screen evolutions --pokemon-id 54
```

Other screen values are `catalog`, `filters`, `details`, `statistics`, `scanner-empty`, and `scanner`.
`--qr-url` supplies a Pokémon URL to the scanner screen. These routes are compiled
out of Release builds; normal launches start at the welcome screen.

## Physical iPhone checklist

- Allow camera access, scan a supported course QR code, and open its detail page.
- Confirm one result per scan, then scan again and clear the result.
- Toggle the torch, dismiss the sheet, and verify the camera stops.
- Deny camera access, verify the explanation and Settings shortcut, then re-enable access.
- Background and foreground the app while the scanner is open.
- Check portrait, landscape, larger text, and VoiceOver on a physical device.

Camera hardware behavior is not covered by simulator tests. School login success
also depends on a working school service and valid credentials; automated tests
cover the response handling without a real account.

## Fixture attribution

`PokedexTests/Fixtures/public-catalog.json` contains a recorded subset of
[TyraDex's public catalog](https://tyradex.app/api/v1/pokemon), retrieved on
December 22, 2026. It is used to exercise the actual API decoder and evolution
relationships without making tests depend on network availability.

`PokedexTests/Fixtures/species.json` contains a recorded English species-description
subset from [PokeAPI](https://pokeapi.co/api/v2/pokemon-species/54/), retrieved on
December 22, 2026.
