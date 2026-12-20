# FuelFit iOS backend connection log

This file tracks every native iOS backend connection so we can stop guessing what is mock and what is real.

## Configuration

- Supabase URL and anon key load from `ios-swiftui/Config/Secrets.xcconfig`.
- iOS bundle/callback target is `com.davidobi.fuelfit`.
- Do not commit real keys; the config file is local/ignored.

## Wired in iOS now

### Auth and profile

- Email sign up, sign in, sign out, password reset: `Supabase.auth`.
- Secure account deletion: Supabase Edge Function `delete-account`.
- Profile discovery/search card data: `user_profiles`.
- Main profile merge/update: `profiles` plus `user_profiles`.
- OAuth callback handled in `FuelFitApp.swift` through the Supabase client.

Needs Xcode/device verification:

- Google callback after the Google iOS client/bundle id change.
- Apple Sign In identity linking.

### Food search and scan

- Food search reads:
  - `global_foods`
  - `nigerian_foods`
  - Open Food Facts public API
- The empty All/search landing state prefetches real `global_foods` and
  `nigerian_foods` rows, caches a pool locally for six hours, and immediately
  shows ten shuffled foods on each new visit.
- Barcode lookup reads:
  - Supabase Edge Function `lookup-food-barcode`
  - `global_foods` barcode fallback
  - Open Food Facts barcode fallback
- Food source labels are intentionally hidden in the iOS UI per current design direction.

Needs production schema verification:

- Exact Nigerian foods relational shape/portion fields against the live Flutter backend.
- Any private API-key-only food functions should stay server-side, not embedded in the iOS app.

### Daily dashboard, diary, and local sync

- Local-first writes queue sync events and flush to Supabase when authenticated.
- Food/activity logs sync with `logged_items`.
- Daily goals sync with `user_daily_goals`.
- Water records sync with `water_intake`.
- Log Water writes locally first, immediately recalculates the dashboard total,
  then queues the same record for authenticated `water_intake` synchronization.
- Pull refresh merges remote rows back into the local snapshot.

Needs production schema verification:

- `logged_items` enum/string values for food vs workout.
- `user_daily_goals` conflict key and all nullable nutrition fields.
- RLS behaviour for anonymous vs signed-in users.

### Friends

- Username/name search reads `user_profiles`.
- Friend request/create/update/delete writes `friends`.
- Friend list uses accepted/pending/rejected statuses from `friends`.

Needs production schema verification:

- Whether Flutter uses follower/following rows, reciprocal friend rows, or one relationship row.
- RLS rules for searching public usernames and seeing friend profiles.

### Runs, activities, and Health

- Run sessions queue to `run_sessions`.
- Route points queue to `run_points`.
- Live Activity UI is native ActivityKit/WidgetKit.
- HealthKit reads/writes are native device-only.

Needs Xcode/device verification:

- HealthKit authorization prompts and data reads.
- Live Activity permission/appearance on device.
- Background location modes and route persistence.

Needs production schema verification:

- `run_sessions.run_id` conflict key.
- `run_points` coordinate/time precision and RLS ownership checks.

## Not backend-backed by design

- Tracking reminders are local iOS notifications after permission.
- The Liquid Glass navigation/sheets are native UI only.
- Export/import is local document picker/share flow unless we add cloud backup later.

## Still to connect or verify after Mac/Xcode pass

- Camera barcode route lifecycle with AVFoundation.
- Food AI scan provider once the AI backend is ready.
- Full Supabase RLS test matrix: profiles, user_profiles, global_foods, nigerian_foods, logged_items, user_daily_goals, friends, water_intake, run_sessions, run_points.
