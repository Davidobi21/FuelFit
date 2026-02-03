// Cron job to sync food databases daily at 1 AM
// This will be triggered by Supabase's pg_cron extension
// Configure in Supabase Dashboard: Database > Cron Jobs

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

async function syncFoodDatabases() {
  console.log("Starting daily food database sync...");

  try {
    // Sync USDA foods (incremental update)
    console.log("Syncing USDA foods...");
    const usdaResponse = await fetch(
      `${SUPABASE_URL}/functions/v1/sync-usda-foods`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
        },
        body: JSON.stringify({
          syncType: "incremental",
          pageSize: 100,
          maxPages: 20, // Limit for daily updates
        }),
      }
    );

    const usdaResult = await usdaResponse.json();
    console.log("USDA sync result:", usdaResult);

    // Wait a bit between syncs to avoid rate limiting
    await new Promise((resolve) => setTimeout(resolve, 5000));

    // Sync Open Food Facts (incremental update)
    console.log("Syncing Open Food Facts...");
    const offResponse = await fetch(
      `${SUPABASE_URL}/functions/v1/sync-openfoodfacts`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`,
        },
        body: JSON.stringify({
          syncType: "incremental",
          pageSize: 100,
          maxPages: 20, // Limit for daily updates
        }),
      }
    );

    const offResult = await offResponse.json();
    console.log("Open Food Facts sync result:", offResult);

    console.log("Daily food database sync completed successfully!");
    return { success: true, usda: usdaResult, openfoodfacts: offResult };
  } catch (error) {
    console.error("Error in daily food sync:", error);
    return { success: false, error: error.message };
  }
}

// Run the sync
syncFoodDatabases();
