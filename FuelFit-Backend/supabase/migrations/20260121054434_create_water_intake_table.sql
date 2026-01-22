-- Create water_intake table for tracking daily water consumption
CREATE TABLE IF NOT EXISTS water_intake (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  amount_fl_oz DECIMAL(5,2) NOT NULL CHECK (amount_fl_oz > 0),
  logged_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  logged_date DATE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_water_intake_user_id 
  ON water_intake(user_id);

CREATE INDEX IF NOT EXISTS idx_water_intake_logged_date 
  ON water_intake(logged_date);

CREATE INDEX IF NOT EXISTS idx_water_intake_user_date 
  ON water_intake(user_id, logged_date);

-- Enable Row Level Security
ALTER TABLE water_intake ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can view their own water intake"
  ON water_intake FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own water intake"
  ON water_intake FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own water intake"
  ON water_intake FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own water intake"
  ON water_intake FOR DELETE
  USING (auth.uid() = user_id);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_water_intake_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for updated_at
CREATE TRIGGER water_intake_updated_at
  BEFORE UPDATE ON water_intake
  FOR EACH ROW
  EXECUTE FUNCTION update_water_intake_updated_at();

-- Add comment
COMMENT ON TABLE water_intake IS 'Stores user water intake logs in fluid ounces';
COMMENT ON COLUMN water_intake.amount_fl_oz IS 'Water amount in fluid ounces';
COMMENT ON COLUMN water_intake.logged_at IS 'Timestamp when the water was logged';
COMMENT ON COLUMN water_intake.logged_date IS 'Date for which the water intake is logged (for daily aggregation)';
