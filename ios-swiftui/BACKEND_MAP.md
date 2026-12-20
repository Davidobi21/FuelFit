# FuelFit backend map for native iOS wiring

This is the working map from the Flutter app and `FuelFit-Backend/supabase` into the native iOS app.

## Supabase project config

- Flutter reads `SUPABASE_PROJECT_URL` and `SUPABASE_PROJECT_ANON_KEY` from the root `.env`.
- Native iOS reads the same values through ignored Xcode config: `ios-swiftui/Config/Secrets.xcconfig`.
- `Debug.xcconfig` and `Release.xcconfig` include `Secrets.xcconfig`.
- Supabase Auth uses this same native config for email sign-up/sign-in, Google, Apple, and password reset. If auth says `invalid API key`, treat it as the same config failure as failed table access.

If the iOS app says `invalid API key`, first check that `Secrets.xcconfig` exists locally and matches `.env`. Do not commit it.

## Direct Supabase tables used by the app

These should be accessed with Supabase `apikey` plus `Authorization: Bearer <session token>` when signed in.

- `user_profiles`
  - Flutter: friends/profile discovery.
  - iOS: auth bootstrap, profile save, friends search/profile rows.
- `friends`
  - Flutter: friends requests and accepted friends.
  - iOS: friends service under Profile; username/name search reads `user_profiles`, add/accept/reject/remove writes this table.
- `water_intake`
  - Flutter: water widget/history.
  - iOS: water logging/sync.
- `global_foods`
  - Flutter: barcode/global food sync/search.
  - iOS: barcode lookup fallback, direct global-food search.
- `food_sync_log`
  - Flutter: food sync diagnostics.
  - iOS: food sync log read.
- `nigerian_foods`
  - Flutter: direct Supabase search with `food_variants` and `nutrition_per_100g`.
  - iOS: direct Nigerian food search added to `FoodSearchService`.
- `logged_items`
  - Flutter: daily food/activity log.
  - iOS: daily tracking sync queue.
- `user_daily_goals`
  - Flutter: current daily goal/dashboard reconciliation.
  - iOS: daily goal sync queue.
- `run_sessions`
  - Flutter: run/walk session persistence.
  - iOS: run session sync queue.
- `run_points`
  - Flutter: route points.
  - iOS: route point sync queue.

## Edge Functions

- `lookup-food-barcode`
  - Auth: Supabase `Authorization` + `apikey`.
  - Checks `global_foods`, then Open Food Facts, then USDA; writes new foods with service role.
  - Native iOS calls this from barcode scan.
- `sync-usda-foods`
  - Admin/scheduled sync into `global_foods`.
  - Requires backend secrets, not normal app UI.
- `sync-openfoodfacts`
  - Admin/scheduled sync into `global_foods`.
  - Requires backend secrets, not normal app UI.
- `get-nigerian-foods`
  - Public/monetized API endpoint.
  - Auth: separate `x-api-key` from backend `api_keys` table.
  - Flutter app does not use this for normal in-app search; it queries `nigerian_foods` directly.
- `get-food-by-id`
  - Public/monetized API endpoint.
  - Auth: separate `x-api-key`.
  - Flutter app’s normal food flow uses direct Supabase tables instead.
- `delete-account`
  - Native iOS scaffold under `ios-swiftui/Supabase/functions`.
  - Auth: Supabase user JWT; function uses service role server-side.

## Backend migrations present locally

- `20260121054434_create_water_intake_table.sql`
- `20260122_create_friends_table.sql`
- `20260126_create_global_foods_table.sql`
- `20260126_setup_food_sync_cron.sql`
- `20260127_add_profile_picture_fields.sql`

## Tables/functions not fully represented in local backend migrations

The Flutter code references these production tables, but their migrations are not present in the local `FuelFit-Backend/supabase/migrations` folder:

- `logged_items`
- `user_daily_goals`
- `run_sessions`
- `run_points`
- Full Nigerian food relational schema around `food_variants`, `nutrition_per_100g`, `food_portions`, `recipe_assumptions`, `food_sources`
- `api_keys`

That means the production Supabase project likely has migrations/data not checked into this local backend folder. Native wiring should be verified against production schema/RLS in Xcode with a real signed-in session.

## Backend parity rule

During native parity work, do not show seeded/mock friend profiles or hardcoded sample food results as if they came from the backend. Empty states are better than fake success because they expose broken config, schema, RLS, or missing data quickly.
