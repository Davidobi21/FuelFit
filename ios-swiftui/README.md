# FuelFit iOS

This is **the main FuelFit iOS app**, built natively in SwiftUI. It replaces the earlier Flutter iOS build in `../ios`; the Flutter app in the repository root continues to ship on Android.

Licensed under the [MIT License](LICENSE).

## Requirements

- macOS with Xcode 26 or later
- iOS 26 SDK; the app’s minimum deployment target is iOS 26
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the project from `project.yml`

## Open in Xcode

```sh
cd ios-swiftui
cp Config/Secrets.xcconfig.example Config/Secrets.xcconfig
xcodegen generate
open FuelFit.xcodeproj
```

The initial shell includes native tab navigation, a Liquid Glass dashboard, a quick-add sheet, Dynamic Type-aware typography, and accessibility labels. It now includes Supabase session restoration plus email/password sign-in and registration. The dashboard still uses preview data until daily tracking is migrated.

Add the values already present in the Flutter `.env` file to the newly copied `Config/Secrets.xcconfig`. Do not commit that file. In the Supabase Auth URL Configuration page, add `com.davidobi.fuelfit://login-callback` and `com.davidobi.fuelfit://reset-password` as redirect URLs before enabling email confirmations or OAuth. Enable the Apple and Google providers in Supabase and add their provider credentials there; the native onboarding buttons already launch those OAuth flows and receive the deep-link callback.

The profile/account area includes a secure account-deletion client call. Deploy `Supabase/functions/delete-account` before testing the destructive delete flow:

```sh
cd ios-swiftui/Supabase
supabase functions deploy delete-account --no-verify-jwt=false
```

Keep the Supabase service-role key server-side only. The iOS app must only contain the public URL and anon key.

The native asset catalog already includes the copied Flutter app-icon artwork, launch logo, brand logo, onboarding/Health imagery, and food empty-state artwork. On the Mac/Xcode pass, verify AppIcon rendering, launch-screen sizing, and copied raster sharpness on iPhone and iPad.

HealthKit is wired through `FuelFit/Resources/FuelFit.entitlements` and `HealthKit.framework`. On the Mac/Xcode pass, verify the Apple developer team has the HealthKit capability enabled for `com.davidobi.fuelfit`, then test the first-run permission sheet on a real device. Once the user completes that sheet, the dashboard connection card is hidden and the pager shows Health data cards.

The run/walk persistent Lock Screen and Dynamic Island UI is scaffolded through ActivityKit and a WidgetKit Live Activity extension target with bundle ID `com.davidobi.fuelfit.liveactivity`. In Xcode, add/verify that extension just like a required capability: target type `Widget Extension`, Live Activity enabled, embedded in the main `com.davidobi.fuelfit` app, then test rendering/update cadence on device.

## Migration order

1. App configuration, Supabase authentication, Keychain session storage, and data models.
2. Dashboard, daily tracking, food search, meal logging, and barcode scanner.
3. Diary, water, settings, export/import, profile, friends, and progress.
4. HealthKit, Core Location, MapKit, workout recording, release hardening, and parity testing.
