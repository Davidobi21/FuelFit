# Supabase Edge Functions

## delete-account

The iOS app calls `delete-account` with the user's normal Supabase session token. The function validates that token, deletes related rows with the service-role key, and then deletes the Auth user through `auth.admin.deleteUser`.

Deploy from a machine with the Supabase CLI:

```sh
cd ios-swiftui/Supabase
supabase link --project-ref YOUR_PROJECT_REF
supabase functions deploy delete-account --no-verify-jwt=false
```

Supabase provides `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` to Edge Functions automatically. If your production schema uses tables beyond the defaults in `delete-account/index.ts`, set `FUELFIT_DELETE_TARGETS` to a comma-separated list of `table:column` pairs, for example:

```sh
supabase secrets set FUELFIT_DELETE_TARGETS="profiles:id,user_profiles:id,logged_items:user_id,friends:user_id,friends:friend_user_id"
```

The service-role key must stay server-side only. Never put it in the iOS app config.
