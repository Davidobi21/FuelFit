<p align="center">
  <img alt="FuelFit logo" src="assets/icon/fuelfit_logo_square.png" width="128" />
  <h1 align="center">FuelFit</h1>
</p>

<p align="center">
  <a href="#license"><img alt="License: MIT, GPLv3 and CC BY 4.0" src="https://img.shields.io/badge/license-MIT%20%7C%20GPLv3%20%7C%20CC%20BY%204.0-blue" /></a>
  <img alt="SwiftUI" src="https://img.shields.io/badge/iOS-SwiftUI-F05138" />
  <img alt="Flutter 3.27.1" src="https://img.shields.io/badge/Android-Flutter%203.27.1-02569B" />
</p>

FuelFit is a nutrition and fitness tracker built for people who eat Nigerian and West African food.

Most calorie trackers rely on Western food databases, where staples such as jollof rice, egusi soup, pounded yam, moi moi and suya are missing or poorly described. FuelFit is built around an original, growing database of Nigerian foods: **266 foods catalogued, 121 with full nutrition data so far** (calories and macros per 100 g, with gram-based portions). The database is open: anyone can use it under [CC BY 4.0](#license).

## What's in this repository

| Path | What it is | License |
| --- | --- | --- |
| `ios-swiftui/` | **The FuelFit iOS app.** Native SwiftUI, designed and built from scratch. See its [README](ios-swiftui/README.md). | MIT |
| `FuelFit-Backend/` | Supabase backend and the hosted Nigerian Foods API. See its [README](FuelFit-Backend/README.md). | MIT |
| `nigerian_foods_production.json` | The Nigerian food database | CC BY 4.0 |
| `lib/`, `android/`, `ios/`, `test/` and other root files | The FuelFit **Android** app, built with Flutter. The Flutter iOS build in `ios/` was the first version of the iOS app and is superseded by `ios-swiftui/`. Based on OpenNutriTracker. | GPLv3 |
| `BACKEND_MAP.md` | Which iOS screens are wired to the real backend | MIT |

## Features

- **Nigerian food database:** 266 Nigerian foods catalogued, 121 with calories and macronutrients so far.
- **Food diary:** log meals and snacks and track daily calorie and macro goals.
- **Barcode scanner:** look up packaged foods by barcode.
- **Activity and water tracking**, plus progress over time.
- **Friends:** connect with friends and share progress.
- **Accounts and sync** through Supabase.
- **iOS:** native SwiftUI app with HealthKit and Live Activities.

## Getting started

- **iOS app:** see [`ios-swiftui/README.md`](ios-swiftui/README.md).
- **Backend and API:** see [`FuelFit-Backend/README.md`](FuelFit-Backend/README.md).

### Android app (Flutter)

Requirements: Flutter **3.27.1** (pinned in `.fvmrc`; [FVM](https://fvm.app) recommended) and a [Supabase](https://supabase.com) project.

1. Create a `.env` file in the repository root. It is git-ignored; never commit it.

   ```env
   FDC_API_KEY=your-usda-fooddata-central-key
   SENTRY_DNS=your-sentry-dsn
   SUPABASE_PROJECT_URL=https://your-project.supabase.co
   SUPABASE_PROJECT_ANON_KEY=your-supabase-anon-key
   ```

2. Install dependencies and generate code:

   ```sh
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

3. Run the app:

   ```sh
   flutter run
   ```

Only public client keys belong in the apps. Keep the Supabase service-role key on the server.

Release builds read their signing settings from `android/key.properties`. That file and the keystore it points to must stay out of the repository; both are git-ignored. Keep the keystore in a password manager or as a CI secret.

## Contributing

Contributions are welcome, especially:

- **Nigerian and West African foods:** nutrition data for the 145 foods that don't have it yet, new foods, corrections to nutrition values, local names and portion sizes. Please cite the source of any nutrition data.
- Bug reports and fixes in the iOS app, the Android app or the backend.

Open an issue to discuss larger changes before starting on them. Contributions are accepted under the license of the part of the repository they change.

## Credits

The **Android (Flutter) app** is based on [OpenNutriTracker](https://github.com/simonoppowa/OpenNutriTracker) by Simon Oppowa and its contributors, and keeps its GPLv3 license.

The **SwiftUI iOS app**, the **Supabase backend and API**, and the **Nigerian food database** are original work for FuelFit and do not come from OpenNutriTracker.

## License

This repository contains parts under different licenses:

- **SwiftUI iOS app** (`ios-swiftui/`) and **backend** (`FuelFit-Backend/`): [MIT License](LICENSE-MIT).
- **Nigerian food database** (`nigerian_foods_production.json`): [Creative Commons Attribution 4.0](LICENSE-DATA.md). You may use it for any purpose, including commercially, as long as you credit FuelFit.
- **Android app** (Flutter: `lib/`, `android/`, `ios/`, `test/` and related build files): [GNU GPL v3.0](LICENSE), as required by OpenNutriTracker.
