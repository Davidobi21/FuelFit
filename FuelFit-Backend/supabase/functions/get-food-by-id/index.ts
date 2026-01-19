import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { corsHeaders } from '../_shared/cors.ts';

serve(async (req) => {
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    // Get API key from request headers
    const apiKey = req.headers.get('x-api-key');
    
    if (!apiKey) {
      return new Response(
        JSON.stringify({ error: 'API key is required' }),
        { 
          status: 401, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        }
      );
    }

    // Initialize Supabase client
    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // Validate API key and check usage limits
    const { data: apiKeyData, error: apiKeyError } = await supabase
      .from('api_keys')
      .select('*')
      .eq('key', apiKey)
      .eq('is_active', true)
      .single();

    if (apiKeyError || !apiKeyData) {
      return new Response(
        JSON.stringify({ error: 'Invalid or inactive API key' }),
        { 
          status: 401, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        }
      );
    }

    // Check if usage limit exceeded
    if (apiKeyData.requests_made >= apiKeyData.requests_limit) {
      return new Response(
        JSON.stringify({ error: 'API usage limit exceeded' }),
        { 
          status: 429, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        }
      );
    }

    // Get food ID from URL path
    const url = new URL(req.url);
    const pathParts = url.pathname.split('/');
    const foodId = pathParts[pathParts.length - 1];

    if (!foodId) {
      return new Response(
        JSON.stringify({ error: 'Food ID is required' }),
        { 
          status: 400, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        }
      );
    }

    // Query for specific food by ID with all related data
    const { data: food, error: foodError } = await supabase
      .from('nigerian_foods')
      .select(`
        *,
        food_variants (
          *,
          nutrition_per_100g (*),
          food_portions (*),
          recipe_assumptions (*),
          food_sources (*)
        )
      `)
      .eq('id', foodId)
      .single();

    if (foodError || !food) {
      return new Response(
        JSON.stringify({ error: 'Food not found' }),
        { 
          status: 404, 
          headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
        }
      );
    }

    // Update API key usage
    await supabase
      .from('api_keys')
      .update({ 
        requests_made: apiKeyData.requests_made + 1,
        last_used_at: new Date().toISOString()
      })
      .eq('id', apiKeyData.id);

    // Return response
    return new Response(
      JSON.stringify({
        success: true,
        data: food,
        usage: {
          requests_made: apiKeyData.requests_made + 1,
          requests_limit: apiKeyData.requests_limit,
          tier: apiKeyData.tier
        }
      }),
      { 
        status: 200, 
        headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
      }
    );

  } catch (error) {
    return new Response(
      JSON.stringify({ 
        error: 'Internal server error',
        message: error.message 
      }),
      { 
        status: 500, 
        headers: { ...corsHeaders, 'Content-Type': 'application/json' } 
      }
    );
  }
});
