-- Add harvest_date column to listings table
ALTER TABLE listings ADD COLUMN IF NOT EXISTS harvest_date timestamp with time zone;
