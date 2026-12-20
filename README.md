<p align="center">
  <img alt="FuelFit logo" src="assets/icon/fuelfit_logo_square.png" width="128" />
  <h1 align="center">FuelFit</h1>
</p>

<p align="center">
  <a href="https://www.gnu.org/licenses/gpl-3.0"><img alt="License: GPLv3" src="https://img.shields.io/badge/license-GPLv3-blue" /></a>
  <img alt="Flutter 3.27.1" src="https://img.shields.io/badge/flutter-3.27.1-02569B" />
</p>

FuelFit is a nutrition and fitness tracker built for people who eat Nigerian and West African food.

Most calorie trackers rely on Western food databases, where staples such as jollof rice, egusi soup, pounded yam, moi moi and suya are missing or poorly described. FuelFit ships with a structured database of **266 Nigerian foods** with nutrition data, so these meals can be logged as accurately as anything else.

> FuelFit is built on [OpenNutriTracker](https://github.com/simonoppowa/OpenNutriTracker) by Simon Oppowa and is licensed under the GNU GPLv3, like the original. See [Credits](#credits).

## Features

- **Nigerian food database:** 266 Nigerian foods with calories and macronutrients, searchable in the app.
- **Food diary:** log meals and snacks and track daily calorie and macro goals.
- **Barcode scanner:** look up packaged foods by barcode.
- **Activity tracking:** log exercise and activities alongside your nutrition.
- **Water tracking:** track daily water intake.
- **Progress:** see trends over time.
- **Friends:** connect with friends and share progress.
- **Accounts and sync:** Supabase authentication and cloud backend.

## Repository layout

| Path | What it is |
| --- | --- |
| `lib/` | Flutter app (Android, and iOS until the native app replaces it) |
| `FuelFit-iOS/` | Native SwiftUI iOS app, in progress (see its [README](FuelFit-iOS/README.md)) |
| `FuelFit-Backend/` | Supabase Edge Functions serving the Nigerian foods API (see its [README](FuelFit-Backend/README.md)) |
| `nigerian_foods_production.json` | The Nigerian food database |
| `BACKEND_MAP.md` | Which iOS screens are wired to the real backend |
| `test/` | Unit and widget tests |

## Getting started (Flutter app)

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

Only public client keys belong in the app. Keep the Supabase service-role key on the server.

### Release signing (Android)

Release builds read their signing settings from `android/key.properties`. That file and the keystore it points to must stay out of the repository; both are git-ignored. Keep the keystore in a password manager or as a CI secret.

## Contributing

Contributions are welcome, especially:

- **Nigerian and West African foods:** new foods, corrections to nutrition values, local names and portion sizes. Please cite the source of any nutrition data.
- Bug reports and fixes in the Flutter or iOS apps.

Open an issue to discuss larger changes before starting on them. By contributing, you agree that your contributions are licensed under the GPLv3.

## Credits

FuelFit is a fork of [OpenNutriTracker](https://github.com/simonoppowa/OpenNutriTracker), created by Simon Oppowa and its contributors. Its food diary, tracking, scanner and much of the app's architecture come from that project.

FuelFit adds the Nigerian food database, a Supabase backend and accounts, social features, water tracking and a native iOS app.

## License

FuelFit is free software, licensed under the [GNU General Public License v3.0](LICENSE), as is OpenNutriTracker. You may use, modify and redistribute it under the same terms.
