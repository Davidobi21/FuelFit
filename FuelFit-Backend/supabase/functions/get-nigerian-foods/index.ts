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

    // Parse query parameters for pagination
    const url = new URL(req.url);
    const page = parseInt(url.searchParams.get('page') || '1');
    const limit = parseInt(url.searchParams.get('limit') || '20');
    const offset = (page - 1) * limit;

    // Optional filters
    const category = url.searchParams.get('category');
    const search = url.searchParams.get('search');

    // Build query - get foods with their variants and nutrition data
    let query = supabase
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
      `, { count: 'exact' });

    // Apply filters if provided
    if (category) {
      query = query.eq('category', category);
    }

    if (search) {
      query = query.or(`name.ilike.%${search}%,description.ilike.%${search}%`);
    }

    // Apply pagination
    query = query.range(offset, offset + limit - 1);

    const { data: foods, error: foodsError, count } = await query;

    if (foodsError) {
      throw foodsError;
    }

    // Update API key usage
    await supabase
      .from('api_keys')
      .update({ 
        requests_made: apiKeyData.requests_made + 1,
        last_used_at: new Date().toISOString()
      })
      .eq('id', apiKeyData.id);

    // Return response with pagination metadata
    return new Response(
      JSON.stringify({
        success: true,
        data: foods,
        pagination: {
          page,
          limit,
          total: count,
          totalPages: Math.ceil((count || 0) / limit)
        },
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
