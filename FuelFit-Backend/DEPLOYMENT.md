# Nigerian Foods API - Deployment Guide

This guide will walk you through deploying your Nigerian Foods API to Supabase.

## 📋 Prerequisites

1. **Supabase Account**
   - Sign up at [supabase.com](https://supabase.com)
   - Create a new project

2. **Supabase CLI**
   ```bash
   # Install via npm
   npm install -g supabase
   
   # Or via Homebrew (macOS)
   brew install supabase/tap/supabase
   
   # Or via Scoop (Windows)
   scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
   scoop install supabase
   ```

3. **Deno** (optional for local testing)
   ```bash
   # Install Deno
   curl -fsSL https://deno.land/install.sh | sh
   ```

## 🗄️ Step 1: Set Up Database

1. **Navigate to your Supabase project dashboard**
   - Go to the SQL Editor

2. **Create the `nigerian_foods` table:**
   ```sql
   CREATE TABLE nigerian_foods (
     id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
     name TEXT NOT NULL,
     description TEXT,
     category TEXT,
     calories NUMERIC,
     protein NUMERIC,
     carbs NUMERIC,
     fats NUMERIC,
     fiber NUMERIC,
     vitamins JSONB,
     minerals JSONB,
     serving_size TEXT,
     ingredients TEXT[],
     preparation_time INTEGER,
     cooking_time INTEGER,
     difficulty_level TEXT,
     region TEXT,
     is_vegetarian BOOLEAN DEFAULT false,
     is_vegan BOOLEAN DEFAULT false,
     allergens TEXT[],
     image_url TEXT,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );

   -- Create indexes for better query performance
   CREATE INDEX idx_nigerian_foods_category ON nigerian_foods(category);
   CREATE INDEX idx_nigerian_foods_name ON nigerian_foods(name);
   CREATE INDEX idx_nigerian_foods_region ON nigerian_foods(region);
   ```

3. **Create the `api_keys` table:**
   ```sql
   CREATE TABLE api_keys (
     id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
     key TEXT UNIQUE NOT NULL,
     user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
     tier TEXT DEFAULT 'free' CHECK (tier IN ('free', 'basic', 'premium', 'enterprise')),
     is_active BOOLEAN DEFAULT true,
     requests_made INTEGER DEFAULT 0,
     requests_limit INTEGER DEFAULT 1000,
     last_used_at TIMESTAMP WITH TIME ZONE,
     expires_at TIMESTAMP WITH TIME ZONE,
     created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
     updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );

   -- Create index for faster API key lookups
   CREATE INDEX idx_api_keys_key ON api_keys(key);
   CREATE INDEX idx_api_keys_user_id ON api_keys(user_id);
   ```

4. **Create a function to generate API keys:**
   ```sql
   CREATE OR REPLACE FUNCTION generate_api_key()
   RETURNS TEXT AS $$
   DECLARE
     characters TEXT := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
     result TEXT := 'nfa_'; -- Nigerian Foods API prefix
     i INTEGER;
   BEGIN
     FOR i IN 1..32 LOOP
       result := result || substr(characters, floor(random() * length(characters) + 1)::int, 1);
     END LOOP;
     RETURN result;
   END;
   $$ LANGUAGE plpgsql;
   ```

5. **Import your food data:**
   - Use the Supabase dashboard to import from `fuel_fit_onefile_db_v1_final.json`
   - Or use the SQL Editor to insert data programmatically

## 🔐 Step 2: Link Your Project

1. **Login to Supabase CLI:**
   ```bash
   supabase login
   ```

2. **Link to your project:**
   ```bash
   supabase link --project-ref your-project-ref
   ```
   
   Find your project ref in your Supabase project settings under "General" → "Reference ID"

## 🚀 Step 3: Deploy Edge Functions

1. **Deploy all functions:**
   ```bash
   supabase functions deploy
   ```

2. **Or deploy individually:**
   ```bash
   supabase functions deploy get-nigerian-foods
   supabase functions deploy get-food-by-id
   ```

3. **Verify deployment:**
   ```bash
   supabase functions list
   ```

## 🔑 Step 4: Set Environment Variables

Your Edge Functions need access to Supabase credentials:

```bash
# These are automatically available in Supabase Edge Functions
# But you can verify them in your project settings:
# Settings → API → Project URL and Service Role Key
```

The following environment variables are automatically injected:
- `SUPABASE_URL` - Your project URL
- `SUPABASE_SERVICE_ROLE_KEY` - Service role key (has admin access)
- `SUPABASE_ANON_KEY` - Anonymous key (for client-side)

## 🧪 Step 5: Test Your API

1. **Get your function URL:**
   - Format: `https://[project-ref].supabase.co/functions/v1/[function-name]`
   - Example: `https://abcdefghijk.supabase.co/functions/v1/get-nigerian-foods`

2. **Create a test API key:**
   ```sql
   INSERT INTO api_keys (key, tier, requests_limit)
   VALUES (generate_api_key(), 'free', 1000)
   RETURNING key;
   ```

3. **Test the endpoints:**
   ```bash
   # Test get-nigerian-foods
   curl -X GET "https://your-project-ref.supabase.co/functions/v1/get-nigerian-foods?page=1&limit=5" \
     -H "x-api-key: your-test-api-key"

   # Test get-food-by-id
   curl -X GET "https://your-project-ref.supabase.co/functions/v1/get-food-by-id/food-uuid" \
     -H "x-api-key: your-test-api-key"
   ```

## 📊 Step 6: Monitor Usage

1. **View function logs:**
   ```bash
   supabase functions logs get-nigerian-foods
   ```

2. **Monitor in dashboard:**
   - Go to Edge Functions → Select function → Logs tab

3. **Track API usage:**
   ```sql
   SELECT 
     key,
     tier,
     requests_made,
     requests_limit,
     last_used_at
   FROM api_keys
   WHERE is_active = true
   ORDER BY requests_made DESC;
   ```

## 🔄 Step 7: Update Functions

When you make changes to your functions:

```bash
# Deploy updated function
supabase functions deploy get-nigerian-foods

# View deployment history
supabase functions list
```

## 🌐 Step 8: Set Up Custom Domain (Optional)

1. Go to Project Settings → API
2. Add custom domain under "Custom Domains"
3. Update DNS records as instructed
4. Your API will be available at: `https://api.yourdomain.com/functions/v1/`

## 💰 Step 9: Implement Monetization

### Create API Tiers

```sql
-- Update API key tiers with different limits
UPDATE api_keys 
SET tier = 'basic', requests_limit = 10000 
WHERE key = 'specific-api-key';

UPDATE api_keys 
SET tier = 'premium', requests_limit = 100000 
WHERE key = 'another-api-key';
```

### Set Up Stripe Integration (Optional)

1. Create Stripe account
2. Add Stripe webhook endpoint
3. Create Edge Function to handle subscription events
4. Update API key tiers based on subscription status

## 🔒 Security Best Practices

1. **Enable Row Level Security (RLS):**
   ```sql
   ALTER TABLE nigerian_foods ENABLE ROW LEVEL SECURITY;
   ALTER TABLE api_keys ENABLE ROW LEVEL SECURITY;

   -- Allow public read access to foods
   CREATE POLICY "Allow public read access" ON nigerian_foods
     FOR SELECT USING (true);

   -- Only service role can manage API keys
   CREATE POLICY "Service role only" ON api_keys
     FOR ALL USING (auth.role() = 'service_role');
   ```

2. **Rate limiting:** Consider implementing additional rate limiting at the Edge Function level

3. **API key rotation:** Implement a system for users to rotate their API keys

## 📈 Scaling Considerations

- **Database indexing:** Ensure proper indexes on frequently queried columns
- **Caching:** Implement caching for frequently accessed data
- **CDN:** Use Supabase's built-in CDN for static assets
- **Connection pooling:** Supabase handles this automatically

## 🐛 Troubleshooting

### Function not deploying
```bash
# Check for syntax errors
deno check supabase/functions/get-nigerian-foods/index.ts

# View detailed logs
supabase functions logs get-nigerian-foods --tail
```

### API key not working
```sql
-- Check if API key exists and is active
SELECT * FROM api_keys WHERE key = 'your-api-key';

-- Reset usage counter
UPDATE api_keys SET requests_made = 0 WHERE key = 'your-api-key';
```

### CORS errors
- Ensure `corsHeaders` are properly imported and applied
- Check browser console for specific CORS error messages

## 📚 Additional Resources

- [Supabase Edge Functions Docs](https://supabase.com/docs/guides/functions)
- [Supabase CLI Reference](https://supabase.com/docs/reference/cli)
- [Deno Deploy Docs](https://deno.com/deploy/docs)

## 🎉 Next Steps

1. **Documentation:** Create API documentation for your users
2. **Dashboard:** Build a user dashboard for API key management
3. **Analytics:** Implement usage analytics and reporting
4. **Webhooks:** Add webhook support for real-time updates
5. **SDKs:** Create client libraries for popular languages
