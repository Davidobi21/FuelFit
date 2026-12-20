# FuelFit native iOS migration audit

Generated from a broad read of the Flutter `lib/` tree and the current native `ios-swiftui/FuelFit` tree.

Inventory snapshot:

- Flutter Dart files reviewed by inventory: 328
- Native Swift files present: 37
- Native target: iOS 26+, bundle ID `com.davidobi.fuelfit`

Latest Windows-side pass:

- Added shared SwiftUI Flutter-parity primitives: neutral grouped canvas, rounded material cards, black pill CTAs, section headers, card rows, 44pt+ touch targets, and restrained green selected/accent treatment.
- Applied the visual primitives to Today/dashboard, Quick Add, Profile, Region & Language, Settings region controls, and Food Search/Add Meal result/detail surfaces.
- Replaced structural emoji macro icons on native food detail with monochrome SF Symbols while preserving the Flutter macro-card hierarchy.
- Added regional localization infrastructure for United States, United Kingdom, and Nigeria: persisted region selection, app-wide SwiftUI `Locale`, currency/body-unit defaults, regional food examples, and search-source hints.
- Added `Localizable.xcstrings` with `en`, `en-GB`, and `en-NG` entries and declared English as the Xcode project development language.
- Added native Supabase backend sync wiring for the existing Flutter backend tables/functions: `user_profiles`, `user_daily_goals`, `logged_items`, `water_intake`, `friends`, `run_sessions`, `run_points`, `global_foods`, `food_sync_log`, `lookup-food-barcode`, and `get-food-by-id`.
- Read the Flutter run foreground-task/tracking flow and added native iOS run Live Activity scaffolding for the always-visible run/walk surface, plus start/pause/end/save haptics.
- Copied Flutter/iOS AppIcon assets into the native asset catalog, added brand/launch/empty-state imagesets, and wired a native launch storyboard.

Still not claimable as visually complete until Mac/Xcode:

- Pixel/screenshot parity for every screen against the Flutter Android reference.
- iOS 26 Liquid Glass tab/sheet behavior on simulator/device.
- Dynamic Type, VoiceOver, landscape/iPad safe-area review.
- Native compile/regression with Xcode 26.

Legend:

- `Native scaffolded`: SwiftUI/native data path exists, but needs Xcode/device verification.
- `Needs Xcode/device`: cannot be finished on Windows because it needs Xcode 26, simulator/device hardware, signing, or Instruments.
- `Needs live Supabase verification`: native wiring exists, but it must be tested with real credentials/session/RLS/Edge Functions.
- `Consolidated Flutter polish parity list`: the only place visual-polish work is tracked.
- `Missing / next`: not yet native or not deep enough for parity.

## Consolidated Flutter polish parity list

This list now contains only polish that is still not honestly complete from Windows. Items completed in code were removed from this master visual-polish bucket and are tracked in the native scaffolded notes below.

App shell and shared widgets:

- Pixel-verify `main_appbar.dart`, `home_appbar.dart`, `dynamic_ont_logo.dart`, `meal_value_unit_text.dart`, and popup-menu visuals against screenshots.
- Final screenshot pass for copy/delete/edit/info/disclaimer dialogs. Native confirmations exist, but exact Flutter dialog typography/spacing still needs iPhone review.
- iOS 26 Liquid Glass tab treatment must be visually verified against Flutter floating navigation on Mac/device.

Onboarding:

- Pixel-level onboarding card/icon/illustration matching against Flutter screenshots.
- Final screenshot pass for Gender, Activity, Workout Frequency, Goal, Desired Weight, Pace, Generate Plan, Loading, Final Overview, and Save Progress hierarchy.
- Email sign-in/sign-up dialog screenshot polish: fields, progress/error states, password visibility, Google/Apple option placement.

Profile/account:

- `setup_profile_photo_page.dart` screenshot parity for the final crop UI.
- Edit gender, goal, height, weight, and PAL dialogs need exact Flutter option-card visual review.
- PDF export flow needs final visual review for date range, email input, PDF preview/export.

Today/home/dashboard:

- Exact painter-level parity for the calorie ring/custom progress painters still needs Xcode screenshot comparison.
- Dashboard recent-upload/loading skeleton states need final screenshot review once backend image data is live.
- Animated number ticker timing needs device review.

Diary/calendar:

- Exact `table_calendar` month range behavior and event-marker position/size need screenshot review.

Food search/add meal/meal detail:

- Edit Meal form still needs serving/unit dropdown conversion polish and final validation/error layout review.
- Create Meal and Add Food forms need final screenshot comparison against Flutter.
- OFF disclaimer/info exists natively; bottom-sheet presentation needs iPhone review.

Barcode/camera/food scanning:

- Product-not-found retry dialog polish against Flutter scanner dialogs.
- `scan_food_page.dart` scanner window dimensions, zoom/torch/capture controls, tutorial copy placement, and result/error flows need device-camera review.

Activities/exercise/run tracking:

- `run_workout_page.dart` map/card/control layout and workout summary sheet need GPS/device screenshot review.
- Recent Health workouts section needs visual review once HealthKit data is available.
- Live Activity lock-screen/Dynamic Island presentation needs iPhone review against the Flutter foreground notification text hierarchy.

Progress:

- Exact custom painters from `chart_painters.dart` still need native chart/screenshot parity review.
- Progress photo timeline remains represented by a native placeholder until the real photo flow is connected.

Friends:

- `friends_page.dart` cards/search/requests need final visual review once real Supabase friend data is wired.

Settings:

- `ExportImportDialog` and `CalculationsDialog` native flows exist, but exact Flutter modal spacing/loading/success/error presentation still needs screenshot review.

## App launch, shared UI, navigation

Native scaffolded:

- Splash and failed bootstrap state.
- iOS 26 TabView/Liquid Glass shell with Today, Progress, Friends, Profile.
- Quick Add bottom sheet.
- Shared glass card theme, monochrome surface, restrained green accent.
- Image full-screen viewer scaffold.
- Local encrypted store + Keychain key.

Needs Xcode/device:

- Launch screen storyboard/static launch asset verification.
- Liquid Glass performance check with Instruments.
- Safe area, iPad keyboard, landscape, Dynamic Type, VoiceOver pass.
- AppIcon rendering and launch-screen logo sizing on real iPhone/iPad.

## Onboarding

Native scaffolded:

- Flutter-matched sequence, conditional goal routes, local draft persistence, sign-in sheet hooks.
- Signed-in onboarding profile bootstrap now upserts `user_profiles` for the existing Flutter backend, with an optional `profiles` upsert if that table exists in production.

Needs live Supabase verification:

- Google/Apple identity linking verification.

## Auth, profile, account

Native scaffolded:

- Email sign-in/up/reset.
- Hosted Google/Apple OAuth flow hooks.
- Profile page, personal details, nutrition goals, BMI, weight history, preferences, reminders, language, PDF export.
- Profile photo selection + center crop.
- Existing Flutter `user_profiles` table upsert during authenticated onboarding/profile bootstrap and ProfileStore first/last/username saves.
- Delete-account Edge Function scaffold.

Needs live Supabase verification:

- Native Google ID-token exchange instead of hosted OAuth if required for production UX.
- Apple account linking conflict handling.
- Profile production verification: avatar URL storage, username uniqueness errors, read-back timing, and any production-only `profiles` onboarding fields.
- Deploy and verify secure `delete-account` endpoint.

## Core data, calculations, local storage

Native scaffolded:

- Models for user/config/intakes/meals/nutriments/tracked days/activities/water/custom foods/saved foods/runs/friends.
- BMI, BMR, TDEE, PAL, MET, macro, unit conversion, calorie-goal calculations.
- Encrypted local snapshot with Keychain key.
- Import-safe decode for newly added arrays.
- Offline-first Supabase sync queue now flushes inserts/updates/deletes to the existing Flutter backend tables and removes completed events locally.
- Remote pull/merge now hydrates logged foods/workouts, water, daily goals, friends, and friend profiles when signed in.

Needs live Supabase verification:

- RLS/session verification for `user_daily_goals`, `logged_items`, `water_intake`, `run_sessions`, `run_points`, `friends`, and `user_profiles`.
- Conflict-resolution tuning after testing real multi-device edits.

Missing / next:

- Full Hive DBO import parity for every generated adapter field and legacy export file.

## Today/home dashboard, streak, water

Native scaffolded:

- Header/avatar, calorie ring, breakdown sheet, nutrition pager, HealthKit page, water quick logging/history/delete, grouped meal list.
- HealthKit connection card hides once configured.
- Food/workout logging now syncs to `logged_items`.
- Daily goal updates now sync to `user_daily_goals`.
- Water create/update/delete now syncs to `water_intake`.

Needs live Supabase verification:

- Signed-in refresh/retry behavior against production `user_daily_goals`, `logged_items`, and `water_intake`.

## Diary/calendar

Native scaffolded:

- Month controls, Monday-first grid, selected/today markers, event/rating dots, selected day summary, activity and meal sections, add/delete/copy/detail flows.
- Signed-in diary refresh can merge remote `logged_items`, `water_intake`, and `user_daily_goals` through the shared Supabase sync service.

Needs live Supabase verification:

- Month/year data loading behavior and home refresh reconciliation.

## Food search, add meal, meal detail

Native scaffolded:

- Add Meal tabs: All, My foods, My meals, Saved foods.
- Search bar, barcode entry, result cards, empty states.
- Open Food Facts live search; local Nigerian/sample/FDC-style suggestions.
- Food detail, manual food, create meal, meal detail/edit/delete/copy.
- DTO mapping for OFF, FDC, Supabase FDC/global foods, Nigerian foods.
- `global_foods` and `food_sync_log` requests now use the signed-in Supabase access token when available.

Needs live Supabase verification:

- USDA/FDC API key flow and pagination.
- Saved foods table and user custom foods sync.
- Image cache manager parity.

## Barcode, camera, and food scanning

Native scaffolded:

- AVFoundation camera preview.
- Permission states, torch, camera switch, barcode detection.
- Supabase `lookup-food-barcode` function call, Open Food Facts fallback.
- Supabase food function calls now use the signed-in access token when available, matching Flutter auth/API-key requirements.
- Scan Food / Nutrition Label / Barcode mode selector.
- Vision OCR hook for nutrition-label capture.
- Food detail handoff.

Needs Xcode/device:

- Real camera session lifecycle on iPhone.
- Torch/camera switching, scanner window alignment, zoom.
- Vision OCR accuracy and barcode duplicate-scan throttling.

Needs live Supabase verification:

- `lookup-food-barcode`, `get-food-by-id`, `global_foods`, `food_sync_log` production verification.
- Auth/API-key behavior and rate limiting.

Missing / next:

- Nutrition-label OCR parsing into calories/macros fields.
- Full food photo recognition result flow.

## Activities, exercise, HealthKit, run tracking

Native scaffolded:

- Activity catalogue/search/recent.
- Activity detail with MET calorie calculation.
- Log Exercise chooser.
- Describe workout, manual calories, weight lifting.
- Run/walk screen with location, map route, duration, distance, pace, calories, start/pause/resume/end.
- ActivityKit Live Activity extension scaffold for an always-visible run/walk surface with distance, duration, pace, calories, paused state, brand-green status accent, and tap-to-return deep link.
- Haptic feedback parity for run start/end, pause/resume selection, and saved workout confirmation.
- HealthKit read and workout write-back.
- `run_sessions` and `run_points` local persistence plus Supabase sync queue flush.

Needs Xcode/device:

- Location permission/background mode behavior.
- Real GPS route updates.
- Add/verify the WidgetKit Live Activity extension in Xcode the same way HealthKit was added: target type `Widget Extension`, Live Activity enabled, bundle ID `com.davidobi.fuelfit.liveactivity`, embedded in the main `com.davidobi.fuelfit` app target.
- Lock Screen/Dynamic Island Live Activity rendering and update cadence.
- Restore active run state after app kill/relaunch to match Flutter `run_tracking_service.dart` SharedPreferences behavior.
- Apple Health read/write authorization edge cases.
- Background tracking equivalent to Flutter foreground task.

Needs live Supabase verification:

- `run_sessions` / `run_points` RLS, no-session retry, and network failure retry on device.

Missing / next:

- Full physical activity catalogue from Flutter data source, not just seed list.
- Edit existing activity flow from diary/detail.

## Progress

Native scaffolded:

- Progress tab with Flutter section coverage: streak, badges, current weight, weight trend, weight progress, weight changes, progress photos placeholder, daily calories, weekly energy, expenditure changes, BMI scale, goal insight, history/range controls.

Needs Xcode/device:

- Swift Charts tooltip/legend accessibility.
- Dynamic Type chart layout.

## Friends

Native scaffolded:

- Friends tab, suggested users, search, requests, accept/reject/remove, profile sheet.
- REST/service sync for `friends` and `user_profiles` now uses the current Supabase session token when available.

Needs live Supabase verification:

- Authenticated current-user IDs, RLS errors, request directionality, duplicate request prevention, accepted/pending/rejected filtering.
- Real profile/shared data query.

## Settings, export/import, privacy, diagnostics

Native scaffolded:

- Settings Center linked from Profile.
- Theme selector.
- Calculation dialog with kcal adjustment and macro sliders.
- Export/import status states.
- ZIP export using Flutter filename: `opennutritracker-export.zip`.
- JSON entries: `user_activity.json`, `user_intake.json`, `user_tracked_day.json`.
- ZIP import with validation and local data replacement.
- Native file importer and ShareLink.
- Privacy policy/external links from `url_const.dart`.
- Terms/disclaimer dialog.
- Delete-all tracking confirmation.
- Diagnostics toggle, logs, Sentry SPM integration, version banner.
- Release gate screen.

Needs Xcode/device:

- Document picker/import from Files app.
- Share sheet/save destinations.
- Sentry package resolution and DSN runtime behavior.

Native scaffolded:

- Sentry DSN and environment setup.
- Imported local records now queue a bulk backend replacement for `logged_items`, `user_activities`/workouts, and daily goals.

Needs live Supabase verification:

- Confirm bulk import semantics against production before using it on a primary account.

## Localization

Flutter source:

- `generated/l10n.dart`
- `generated/intl/messages_en.dart`
- `messages_de.dart`
- `messages_tr.dart`

Native scaffolded:

- `Localizable.xcstrings` with `en`, `en-GB`, and `en-NG`.
- Region selector persists United States, United Kingdom, and Nigeria.
- SwiftUI app locale updates from the selected region.

Missing / next:

- Replace hardcoded Swift strings across all screens.
- Expand localized string keys for every user-facing string.

## Assets and visuals

Native scaffolded:

- App icon set copied from the existing Flutter iOS `AppIcon.appiconset` into native `Assets.xcassets`.
- Native launch storyboard added with the FuelFit square logo.
- Flutter image assets copied into named native imagesets: `BrandLogo`, `BrandLogoLight`, `LaunchLogo`, `GeneratePlan`, `WalkingHealth`, and `EmptyFood`.
- Native onboarding/sign-in/Health connection/food empty states now reference those assets.
- Current native functional icons are SF Symbols except copied brand/illustration assets and remote/user food photos.
- Source-level icon audit found native functional icon calls using SF Symbols; no obvious emoji-as-structural-icon usage found in Swift.

Needs Xcode/device:

- Verify AppIcon slots, rounded-mask appearance, light/dark launch screen appearance, and App Store 1024px icon metadata.
- Verify copied Flutter raster illustrations look crisp at iPhone/iPad sizes; replace with vector/PDF assets if any are blurry.
- Final screenshot icon audit: confirm SF Symbol choices, stroke weight, selected states, and copied illustration balance screen-by-screen.

Missing / next:

- Official Google/Apple sign-in button assets if required.

## Testing and release

Needs Xcode/device:

- Generate Xcode project with XcodeGen.
- Build with Xcode 26.
- Confirm required capabilities/targets in Xcode: HealthKit, background location, camera/photo permissions, and add/verify the WidgetKit Live Activity extension for persistent Lock Screen/Dynamic Island run UI just like a required native capability.
- Simulator smoke test.
- Real device tests for camera, HealthKit, location, Sign in with Apple, Google callback, file import/share.
- Instruments: Liquid Glass performance, memory, camera/session leaks, map tracking battery.
- VoiceOver, Dynamic Type largest size, Reduce Motion, dark mode, keyboard navigation on iPad, safe areas, landscape.
- TestFlight archive/upload.
- App Store privacy nutrition labels and entitlement review.

## High-priority next order

1. Mac/Xcode compile fix pass. Many native files are scaffolded but cannot be compiled on Windows.
2. Live Supabase verification pass for the native backend wiring: auth session, RLS, Edge Functions, table payloads, and retry behavior.
3. Device hardware pass: camera, barcode, OCR, HealthKit, GPS/background location.
4. Flutter visual parity pass screen-by-screen with screenshots.
5. Localization pass for United States, United Kingdom, and Nigeria English variants.
6. Release assets/signing/TestFlight gate.

