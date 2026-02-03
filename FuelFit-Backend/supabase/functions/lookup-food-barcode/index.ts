// Supabase Edge Function to lookup food by barcode
// First checks local database, then falls back to external APIs if not found

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";
import { corsHeaders } from "../_shared/cors.ts";

const OFF_BASE_URL = "https://world.openfoodfacts.org";
const USDA_API_KEY = Deno.env.get("USDA_API_KEY") || "DEMO_KEY";
const USDA_BASE_URL = "https://api.nal.usda.gov/fdc/v1";

serve(async (req) => {
  // Handle CORS
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      {
        global: {
          headers: { Authorization: req.headers.get("Authorization")! },
        },
      }
    );

    // Verify user is authenticated
    const {
      data: { user },
      error: userError,
    } = await supabaseClient.auth.getUser();

    if (userError || !user) {
      return new Response(
        JSON.stringify({ error: "Unauthorized" }),
        {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    const { barcode } = await req.json();

    if (!barcode) {
      return new Response(
        JSON.stringify({ error: "Barcode is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    console.log(`Looking up barcode: ${barcode}`);

    // Step 1: Check local database first
    const { data: localFood, error: localError } = await supabaseClient
      .from("global_foods")
      .select("*")
      .eq("barcode", barcode)
      .limit(1)
      .single();

    if (localFood && !localError) {
      console.log(`Found in local database: ${localFood.name}`);
      return new Response(
        JSON.stringify({
          success: true,
          source: "local",
          food: localFood,
        }),
        {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // Step 2: Try Open Food Facts API
    console.log("Not found locally, checking Open Food Facts...");
    const offFood = await lookupOpenFoodFacts(barcode);
    
    if (offFood) {
      // Save to database for future lookups
      const serviceClient = createClient(
        Deno.env.get("SUPABASE_URL") ?? "",
        Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
      );

      await serviceClient.from("global_foods").insert(offFood);

      return new Response(
        JSON.stringify({
          success: true,
          source: "openfoodfacts",
          food: offFood,
        }),
        {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // Step 3: Try USDA API (less likely to have barcode data, but worth trying)
    console.log("Not found in Open Food Facts, checking USDA...");
    const usdaFood = await lookupUSDA(barcode);
    
    if (usdaFood) {
      // Save to database for future lookups
      const serviceClient = createClient(
        Deno.env.get("SUPABASE_URL") ?? "",
        Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
      );

      await serviceClient.from("global_foods").insert(usdaFood);

      return new Response(
        JSON.stringify({
          success: true,
          source: "usda",
          food: usdaFood,
        }),
        {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // Not found anywhere
    return new Response(
      JSON.stringify({
        success: false,
        error: "Food not found",
        message: "This barcode was not found in our database or external sources.",
      }),
      {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    console.error("Error in barcode lookup:", error);
    return new Response(
      JSON.stringify({
        success: false,
        error: error.message,
      }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});

async function lookupOpenFoodFacts(barcode: string): Promise<any | null> {
  try {
    const response = await fetch(
      `${OFF_BASE_URL}/api/v0/product/${barcode}.json`,
      {
        headers: {
          "User-Agent": "FuelFit - Fitness Tracking App - Version 1.0",
        },
      }
    );

    if (!response.ok) return null;

    const data = await response.json();
    
    if (data.status !== 1 || !data.product) return null;

    const product = data.product;
    const n = product.nutriments || {};

    const allergens = product.allergens
      ? product.allergens.split(",").map((a: string) => a.trim())
      : [];

    return {
      source: "openfoodfacts",
      external_id: barcode,
      barcode: barcode,
      name: product.product_name || "Unknown Product",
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
      sodium: n["sodium_100g"] ? n["sodium_100g"] * 1000 : 0,
      saturated_fat: n["saturated-fat_100g"] || 0,
      trans_fat: n["trans-fat_100g"] || 0,
      cholesterol: n["cholesterol_100g"] ? n["cholesterol_100g"] * 1000 : 0,
      potassium: n["potassium_100g"] ? n["potassium_100g"] * 1000 : 0,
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
  } catch (error) {
    console.error("Error looking up Open Food Facts:", error);
    return null;
  }
}

async function lookupUSDA(barcode: string): Promise<any | null> {
  try {
    // USDA search by UPC/GTIN
    const response = await fetch(
      `${USDA_BASE_URL}/foods/search?api_key=${USDA_API_KEY}&query=${barcode}&dataType=Branded`,
      {
        headers: {
          "Content-Type": "application/json",
        },
      }
    );

    if (!response.ok) return null;

    const data = await response.json();
    
    if (!data.foods || data.foods.length === 0) return null;

    const food = data.foods[0];

    // Extract nutrients
    const nutrients: Record<string, number> = {};
    const NUTRIENT_MAP: Record<number, string> = {
      1008: "calories",
      1003: "protein",
      1005: "carbohydrates",
      1004: "fat",
      1079: "fiber",
      2000: "sugar",
      1093: "sodium",
      1258: "saturated_fat",
      1257: "trans_fat",
      1253: "cholesterol",
      1092: "potassium",
      1106: "vitamin_a",
      1162: "vitamin_c",
      1087: "calcium",
      1089: "iron",
    };

    for (const nutrient of food.foodNutrients || []) {
      const mappedName = NUTRIENT_MAP[nutrient.nutrientId];
      if (mappedName) {
        nutrients[mappedName] = nutrient.value;
      }
    }

    return {
      source: "usda",
      external_id: food.fdcId.toString(),
      barcode: food.gtinUpc || barcode,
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
      allergens: [],
      image_url: null,
      last_synced_at: new Date().toISOString(),
    };
  } catch (error) {
    console.error("Error looking up USDA:", error);
    return null;
  }
}

function parseServingSize(servingSize?: string): number {
  if (!servingSize) return 100;
  
  const match = servingSize.match(/(\d+)/);
  return match ? parseInt(match[1]) : 100;
}
