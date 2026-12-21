# Flower（花開倒數）

Calm iOS countdown app built with SwiftUI. Set an end date, plant a mystery seed, watch it grow, water daily (optional note slips), and learn the flower species only on the end day. Blooms go into a local journal. No login, no backend.

## Requirements

- macOS with **Xcode 15+**
- iOS **17.0+** simulator or device

## Open & run

1. Clone this repo.
2. Open `Flower/Flower.xcodeproj` in Xcode.
3. Select an iPhone simulator (or a signed-in device).
4. Press **Run** (⌘R).

Bundle ID: `com.pinky030.Flower`

## What’s included

- **Shelf home** — up to 5 pots shown together on a centered front-facing A-frame stand, each with a name label; nearest end-date pot emphasized; tap for detail
- **Create** — required name, optional reminders with add and delete, end date ≥ 1 day away
- **Growth** — calendar-based stages only; watering never speeds growth
- **Watering** — once per day; if any reminder exists, ~50–65% chance to show one of them on a note slip
- **Reveal** — on end day only; species added to journal; pot clears
- **Journal** — species, countdown name, reminder messages
- **Settings** — background/text color presets; Traditional Chinese ↔ English
- **Persistence** — `UserDefaults` + Codable (`PersistenceStore`)

## Project layout

```
Flower/
  Flower.xcodeproj
  Flower/
    FlowerApp.swift
    RootTabView.swift
    Models/
    Services/
    Views/
    Resources/Assets.xcassets
```
