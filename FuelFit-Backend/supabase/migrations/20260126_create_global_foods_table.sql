-- Create global_foods table for storing foods from external APIs
-- This is separate from nigerian_foods to keep data sources organized

CREATE TABLE IF NOT EXISTS global_foods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Source tracking
    source TEXT NOT NULL CHECK (source IN ('usda', 'openfoodfacts', 'manual')),
    external_id TEXT NOT NULL, -- ID from the external API
    barcode TEXT, -- UPC/EAN barcode if available
    
    -- Basic food information
    name TEXT NOT NULL,
    brand TEXT,
    description TEXT,
    
    -- Nutritional information (per 100g unless specified)
    serving_size NUMERIC,
    serving_unit TEXT DEFAULT 'g',
    
    calories NUMERIC NOT NULL,
    protein NUMERIC DEFAULT 0,
    carbohydrates NUMERIC DEFAULT 0,
    fat NUMERIC DEFAULT 0,
    fiber NUMERIC DEFAULT 0,
    sugar NUMERIC DEFAULT 0,
    sodium NUMERIC DEFAULT 0,
    
    -- Additional nutrients (optional)
    saturated_fat NUMERIC DEFAULT 0,
    trans_fat NUMERIC DEFAULT 0,
    cholesterol NUMERIC DEFAULT 0,
    potassium NUMERIC DEFAULT 0,
    vitamin_a NUMERIC DEFAULT 0,
    vitamin_c NUMERIC DEFAULT 0,
    calcium NUMERIC DEFAULT 0,
    iron NUMERIC DEFAULT 0,
    
    -- Metadata
    category TEXT,
    ingredients TEXT,
    allergens TEXT[],
    image_url TEXT,
    
    -- Tracking
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_synced_at TIMESTAMPTZ DEFAULT NOW(),
    
    -- Ensure unique combination of source and external_id
    UNIQUE(source, external_id)
);

-- Create indexes for fast lookups
CREATE INDEX idx_global_foods_barcode ON global_foods(barcode) WHERE barcode IS NOT NULL;
CREATE INDEX idx_global_foods_name ON global_foods USING gin(to_tsvector('english', name));
CREATE INDEX idx_global_foods_source ON global_foods(source);
CREATE INDEX idx_global_foods_updated_at ON global_foods(updated_at);

-- Create a function to update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_global_foods_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update updated_at
CREATE TRIGGER trigger_update_global_foods_updated_at
    BEFORE UPDATE ON global_foods
    FOR EACH ROW
    EXECUTE FUNCTION update_global_foods_updated_at();

-- Create a table to track sync status
CREATE TABLE IF NOT EXISTS food_sync_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source TEXT NOT NULL,
    sync_type TEXT NOT NULL CHECK (sync_type IN ('full', 'incremental')),
    started_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    status TEXT CHECK (status IN ('running', 'completed', 'failed')),
    records_processed INTEGER DEFAULT 0,
    records_added INTEGER DEFAULT 0,
    records_updated INTEGER DEFAULT 0,
    error_message TEXT,
    metadata JSONB
);

CREATE INDEX idx_food_sync_log_source ON food_sync_log(source);
CREATE INDEX idx_food_sync_log_started_at ON food_sync_log(started_at DESC);

-- Enable Row Level Security
ALTER TABLE global_foods ENABLE ROW LEVEL SECURITY;
ALTER TABLE food_sync_log ENABLE ROW LEVEL SECURITY;

-- Allow all authenticated users to read global_foods
CREATE POLICY "Allow authenticated users to read global_foods"
    ON global_foods
    FOR SELECT
    TO authenticated
    USING (true);

-- Only service role can insert/update/delete global_foods (for sync functions)
CREATE POLICY "Allow service role to manage global_foods"
    ON global_foods
    FOR ALL
    TO service_role
    USING (true)
    WITH CHECK (true);

-- Allow service role to manage sync logs
CREATE POLICY "Allow service role to manage food_sync_log"
    ON food_sync_log
    FOR ALL
    TO service_role
    USING (true)
    WITH CHECK (true);

-- Allow authenticated users to read sync logs
CREATE POLICY "Allow authenticated users to read food_sync_log"
    ON food_sync_log
    FOR SELECT
    TO authenticated
    USING (true);
