// Supabase Edge Function to sync foods from USDA FoodData Central
// API Documentation: https://fdc.nal.usda.gov/api-guide.html
// Free API - No authentication required for basic access

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const USDA_API_KEY = Deno.env.get("USDA_API_KEY") || "DEMO_KEY"; // Get free key at https://fdc.nal.usda.gov/api-key-signup.html
const USDA_BASE_URL = "https://api.nal.usda.gov/fdc/v1";

interface USDAFood {
  fdcId: number;
  description: string;
  brandOwner?: string;
  brandName?: string;
  gtinUpc?: string;
  servingSize?: number;
  servingSizeUnit?: string;
  foodNutrients: Array<{
    nutrientId: number;
    nutrientName: string;
    value: number;
    unitName: string;
  }>;
  foodCategory?: {
    description: string;
  };
  ingredients?: string;
  foodCode?: string;
}

// Nutrient ID mapping from USDA to our schema
const NUTRIENT_MAP: Record<number, string> = {
  1008: "calories", // Energy (kcal)
  1003: "protein", // Protein
  1005: "carbohydrates", // Carbohydrate
  1004: "fat", // Total lipid (fat)
  1079: "fiber", // Fiber, total dietary
  2000: "sugar", // Sugars, total
  1093: "sodium", // Sodium
  1258: "saturated_fat", // Fatty acids, total saturated
  1257: "trans_fat", // Fatty acids, total trans
  1253: "cholesterol", // Cholesterol
  1092: "potassium", // Potassium
  1106: "vitamin_a", // Vitamin A, RAE
  1162: "vitamin_c", // Vitamin C
  1087: "calcium", // Calcium
  1089: "iron", // Iron
};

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

    const { syncType = "incremental", pageSize = 200, maxPages = 50 } = await req.json();

    // Create sync log entry
    const { data: syncLog, error: syncLogError } = await supabaseClient
      .from("food_sync_log")
      .insert({
        source: "usda",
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
      // Fetch foods from USDA API
      while (currentPage <= maxPages) {
        console.log(`Fetching USDA page ${currentPage}...`);

        const response = await fetch(
          `${USDA_BASE_URL}/foods/search?api_key=${USDA_API_KEY}&pageSize=${pageSize}&pageNumber=${currentPage}&dataType=Branded,Foundation,SR Legacy`,
          {
            headers: {
              "Content-Type": "application/json",
            },
          }
        );

        if (!response.ok) {
          throw new Error(`USDA API error: ${response.statusText}`);
        }

        const data = await response.json();
        const foods = data.foods || [];

        if (foods.length === 0) break;

        // Process each food item
        for (const food of foods) {
          try {
            const processedFood = processUSDAFood(food);
            
            // Upsert into database
            const { error: upsertError } = await supabaseClient
              .from("global_foods")
              .upsert(processedFood, {
                onConflict: "source,external_id",
                ignoreDuplicates: false,
              });

            if (upsertError) {
              console.error(`Error upserting food ${food.fdcId}:`, upsertError);
            } else {
              totalProcessed++;
              // Check if it was an insert or update (simplified - count as added)
              totalAdded++;
            }
          } catch (error) {
            console.error(`Error processing food ${food.fdcId}:`, error);
          }
        }

        // Check if there are more pages
        if (foods.length < pageSize || currentPage >= maxPages) break;
        currentPage++;

        // Rate limiting - wait 1 second between requests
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
          message: `USDA sync completed`,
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
    console.error("Error in USDA sync:", error);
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

function processUSDAFood(food: USDAFood): any {
  // Extract nutrients
  const nutrients: Record<string, number> = {};
  
  for (const nutrient of food.foodNutrients || []) {
    const mappedName = NUTRIENT_MAP[nutrient.nutrientId];
    if (mappedName) {
      // Convert to per 100g if needed
      let value = nutrient.value;
      
      // USDA provides values per 100g for most nutrients
      nutrients[mappedName] = value;
    }
  }

  return {
    source: "usda",
    external_id: food.fdcId.toString(),
    barcode: food.gtinUpc || null,
    name: food.description,
    brand: food.brandOwner || food.brandName || null,
    description: food.description,
    serving_size: food.servingSize || 100,
    serving_unit: food.servingSizeUnit || "g",
    calories: nutrients.calories || 0,
    protein: nutrients.protein || 0,
    carbohydrates: nutrients.carbohydrates || 0,
    fat: nutrients.fat || 0,
    fiber: nutrients.fiber || 0,
    sugar: nutrients.sugar || 0,
    sodium: nutrients.sodium || 0,
    saturated_fat: nutrients.saturated_fat || 0,
    trans_fat: nutrients.trans_fat || 0,
    cholesterol: nutrients.cholesterol || 0,
    potassium: nutrients.potassium || 0,
    vitamin_a: nutrients.vitamin_a || 0,
    vitamin_c: nutrients.vitamin_c || 0,
    calcium: nutrients.calcium || 0,
    iron: nutrients.iron || 0,
    category: food.foodCategory?.description || null,
    ingredients: food.ingredients || null,
    allergens: [], // USDA doesn't provide allergen info in a structured way
    image_url: null,
    last_synced_at: new Date().toISOString(),
  };
}
