// Supabase Edge Function to sync foods from Open Food Facts
// API Documentation: https://wiki.openfoodfacts.org/API
// Free and open-source - No API key required

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const OFF_BASE_URL = "https://world.openfoodfacts.org";

interface OpenFoodFactsProduct {
  code: string; // Barcode
  product_name: string;
  brands?: string;
  generic_name?: string;
  quantity?: string;
  serving_size?: string;
  nutriments: {
    "energy-kcal_100g"?: number;
    "proteins_100g"?: number;
    "carbohydrates_100g"?: number;
    "fat_100g"?: number;
    "fiber_100g"?: number;
    "sugars_100g"?: number;
    "sodium_100g"?: number;
    "saturated-fat_100g"?: number;
    "trans-fat_100g"?: number;
    "cholesterol_100g"?: number;
    "potassium_100g"?: number;
    "vitamin-a_100g"?: number;
    "vitamin-c_100g"?: number;
    "calcium_100g"?: number;
    "iron_100g"?: number;
  };
  categories?: string;
  ingredients_text?: string;
  allergens?: string;
  image_url?: string;
  image_front_url?: string;
}

serve(async (req) => {
  // Handle CORS
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
        "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
    );

    const { syncType = "incremental", pageSize = 100, maxPages = 100 } = await req.json();

    // Create sync log entry
    const { data: syncLog, error: syncLogError } = await supabaseClient
      .from("food_sync_log")
      .insert({
        source: "openfoodfacts",
        sync_type: syncType,
        status: "running",
      })
      .select()
      .single();

    if (syncLogError) throw syncLogError;

    let totalProcessed = 0;
    let totalAdded = 0;
    let totalUpdated = 0;
    let currentPage = 1;

    try {
      // Fetch foods from Open Food Facts API
      // We'll use the search API to get products with complete nutrition data
      while (currentPage <= maxPages) {
        console.log(`Fetching Open Food Facts page ${currentPage}...`);

        const response = await fetch(
          `${OFF_BASE_URL}/cgi/search.pl?search_simple=1&action=process&json=1&page_size=${pageSize}&page=${currentPage}&fields=code,product_name,brands,generic_name,quantity,serving_size,nutriments,categories,ingredients_text,allergens,image_url,image_front_url`,
          {
            headers: {
              "User-Agent": "FuelFit - Fitness Tracking App - Version 1.0",
              "Content-Type": "application/json",
            },
          }
        );

        if (!response.ok) {
          throw new Error(`Open Food Facts API error: ${response.statusText}`);
        }

        const data = await response.json();
        const products = data.products || [];

        if (products.length === 0) break;

        // Process each product
        for (const product of products) {
          try {
            // Only process products with valid nutrition data
            if (!product.nutriments || !product.product_name) continue;

            const processedFood = processOpenFoodFactsProduct(product);
            
            // Upsert into database
            const { error: upsertError } = await supabaseClient
              .from("global_foods")
              .upsert(processedFood, {
                onConflict: "source,external_id",
                ignoreDuplicates: false,
              });

            if (upsertError) {
              console.error(`Error upserting product ${product.code}:`, upsertError);
            } else {
              totalProcessed++;
              totalAdded++;
            }
          } catch (error) {
            console.error(`Error processing product ${product.code}:`, error);
          }
        }

        // Check if there are more pages
        if (products.length < pageSize || currentPage >= maxPages) break;
        currentPage++;

        // Rate limiting - wait 1 second between requests to be respectful
        await new Promise((resolve) => setTimeout(resolve, 1000));
      }

      // Update sync log as completed
      await supabaseClient
        .from("food_sync_log")
        .update({
          status: "completed",
          completed_at: new Date().toISOString(),
          records_processed: totalProcessed,
          records_added: totalAdded,
          records_updated: totalUpdated,
          metadata: { pages_fetched: currentPage - 1 },
        })
        .eq("id", syncLog.id);

      return new Response(
        JSON.stringify({
          success: true,
          message: `Open Food Facts sync completed`,
          stats: {
            processed: totalProcessed,
            added: totalAdded,
            updated: totalUpdated,
            pages: currentPage - 1,
          },
        }),
        {
          headers: {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
          },
        }
      );
    } catch (error) {
      // Update sync log as failed
      await supabaseClient
        .from("food_sync_log")
        .update({
          status: "failed",
          completed_at: new Date().toISOString(),
          records_processed: totalProcessed,
          records_added: totalAdded,
          records_updated: totalUpdated,
          error_message: error.message,
        })
        .eq("id", syncLog.id);

      throw error;
    }
  } catch (error) {
    console.error("Error in Open Food Facts sync:", error);
    return new Response(
      JSON.stringify({
        success: false,
        error: error.message,
      }),
      {
        status: 500,
        headers: {
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        },
      }
    );
  }
});

function processOpenFoodFactsProduct(product: OpenFoodFactsProduct): any {
  const n = product.nutriments;

  // Parse allergens
  const allergens = product.allergens
    ? product.allergens.split(",").map((a) => a.trim())
    : [];

  return {
    source: "openfoodfacts",
    external_id: product.code,
    barcode: product.code,
    name: product.product_name,
    brand: product.brands || null,
    description: product.generic_name || product.product_name,
    serving_size: parseServingSize(product.serving_size),
    serving_unit: "g",
    calories: n["energy-kcal_100g"] || 0,
    protein: n["proteins_100g"] || 0,
    carbohydrates: n["carbohydrates_100g"] || 0,
    fat: n["fat_100g"] || 0,
    fiber: n["fiber_100g"] || 0,
    sugar: n["sugars_100g"] || 0,
    sodium: n["sodium_100g"] ? n["sodium_100g"] * 1000 : 0, // Convert g to mg
    saturated_fat: n["saturated-fat_100g"] || 0,
    trans_fat: n["trans-fat_100g"] || 0,
    cholesterol: n["cholesterol_100g"] ? n["cholesterol_100g"] * 1000 : 0, // Convert g to mg
    potassium: n["potassium_100g"] ? n["potassium_100g"] * 1000 : 0, // Convert g to mg
    vitamin_a: n["vitamin-a_100g"] || 0,
    vitamin_c: n["vitamin-c_100g"] || 0,
    calcium: n["calcium_100g"] || 0,
    iron: n["iron_100g"] || 0,
    category: product.categories?.split(",")[0]?.trim() || null,
    ingredients: product.ingredients_text || null,
    allergens: allergens,
    image_url: product.image_front_url || product.image_url || null,
    last_synced_at: new Date().toISOString(),
  };
}

function parseServingSize(servingSize?: string): number {
  if (!servingSize) return 100;
  
  // Try to extract number from serving size string
  const match = servingSize.match(/(\d+)/);
  return match ? parseInt(match[1]) : 100;
}
