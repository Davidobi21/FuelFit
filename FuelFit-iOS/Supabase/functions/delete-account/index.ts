import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "DELETE, OPTIONS",
};

type DeleteTarget = {
  table: string;
  column: string;
};

const defaultTargets: DeleteTarget[] = [
  { table: "profiles", column: "id" },
  { table: "user_profiles", column: "id" },
  { table: "daily_goals", column: "user_id" },
  { table: "logged_items", column: "user_id" },
  { table: "nutrition_entries", column: "user_id" },
  { table: "weight_entries", column: "user_id" },
  { table: "friends", column: "user_id" },
  { table: "friends", column: "friend_user_id" },
];

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "DELETE") {
    return json({ error: "Method not allowed" }, 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const authorization = request.headers.get("Authorization");

  if (!supabaseUrl || !serviceRoleKey) {
    return json({ error: "Server is missing Supabase service-role configuration" }, 500);
  }

  if (!authorization?.startsWith("Bearer ")) {
    return json({ error: "Missing bearer token" }, 401);
  }

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const jwt = authorization.replace("Bearer ", "");
  const { data, error: userError } = await admin.auth.getUser(jwt);

  if (userError || !data.user) {
    return json({ error: "Invalid or expired user token" }, 401);
  }

  const userId = data.user.id;
  const failures: string[] = [];

  for (const target of configuredTargets()) {
    const { error } = await admin.from(target.table).delete().eq(target.column, userId);
    if (error && !isMissingTableError(error.message)) {
      failures.push(`${target.table}.${target.column}: ${error.message}`);
    }
  }

  if (failures.length > 0) {
    return json({ error: "Could not delete all related user data", failures }, 500);
  }

  const { error: deleteError } = await admin.auth.admin.deleteUser(userId);
  if (deleteError) {
    return json({ error: deleteError.message }, 500);
  }

  return json({ ok: true });
});

function configuredTargets(): DeleteTarget[] {
  const raw = Deno.env.get("FUELFIT_DELETE_TARGETS");
  if (!raw) return defaultTargets;

  return raw
    .split(",")
    .map((value) => value.trim())
    .filter(Boolean)
    .map((value) => {
      const [table, column = "user_id"] = value.split(":");
      return { table, column };
    });
}

function isMissingTableError(message: string): boolean {
  return message.includes("Could not find the table") || message.includes("does not exist");
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
