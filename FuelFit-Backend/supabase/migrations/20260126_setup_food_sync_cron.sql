-- Set up pg_cron for daily food database synchronization
-- This will run at 1:00 AM UTC every day

-- Enable pg_cron extension if not already enabled
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Schedule daily food sync at 1:00 AM UTC
-- Note: Adjust the time zone as needed for your deployment
SELECT cron.schedule(
    'daily-food-sync',           -- Job name
    '0 1 * * *',                 -- Cron expression: At 1:00 AM every day
    $$
    -- Call the sync functions via HTTP
    -- This requires the http extension
    SELECT
        net.http_post(
            url := current_setting('app.supabase_url') || '/functions/v1/sync-usda-foods',
            headers := jsonb_build_object(
                'Content-Type', 'application/json',
                'Authorization', 'Bearer ' || current_setting('app.service_role_key')
            ),
            body := jsonb_build_object(
                'syncType', 'incremental',
                'pageSize', 100,
                'maxPages', 20
            )
        );
    $$
);

-- Alternative: If you prefer to use Supabase Edge Functions with cron
-- You can also set this up in the Supabase Dashboard:
-- 1. Go to Database > Cron Jobs
-- 2. Create a new cron job with schedule: 0 1 * * *
-- 3. Use the SQL command above or call your edge function

-- Create a function to manually trigger the sync (useful for testing)
CREATE OR REPLACE FUNCTION trigger_food_sync()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    result jsonb;
BEGIN
    -- This is a placeholder - actual implementation would call the edge functions
    -- In practice, you'd trigger this from your application or use Supabase's function invocation
    
    INSERT INTO food_sync_log (source, sync_type, status)
    VALUES ('manual', 'full', 'running')
    RETURNING jsonb_build_object('message', 'Sync triggered manually', 'id', id) INTO result;
    
    RETURN result;
END;
$$;

-- Grant execute permission to authenticated users (optional - you may want to restrict this)
-- GRANT EXECUTE ON FUNCTION trigger_food_sync() TO authenticated;

COMMENT ON FUNCTION trigger_food_sync() IS 'Manually trigger food database synchronization';
