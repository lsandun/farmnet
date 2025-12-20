-- ==========================================
-- FarmNet V2 - FINAL DATABASE FIX v2
-- Run this in Supabase SQL Editor
-- ==========================================

-- 1. Ensure 'listings' table has ALL required columns
ALTER TABLE listings ADD COLUMN IF NOT EXISTS harvest_date timestamp with time zone;
ALTER TABLE listings ADD COLUMN IF NOT EXISTS expiry_date timestamp with time zone;
ALTER TABLE listings ADD COLUMN IF NOT EXISTS is_active boolean DEFAULT true;
ALTER TABLE listings ADD COLUMN IF NOT EXISTS image_urls text[];
ALTER TABLE listings ADD COLUMN IF NOT EXISTS min_order_qty_kg numeric DEFAULT 1.0;
ALTER TABLE listings ADD COLUMN IF NOT EXISTS quantity_available numeric DEFAULT 0; -- Ensure this exists

-- 2. Rename columns to standard names if they exist incorrectly
DO $$
BEGIN
  -- Fix price column
  IF EXISTS(SELECT * FROM information_schema.columns WHERE table_name = 'listings' AND column_name = 'price_per_unit') THEN
    ALTER TABLE listings RENAME COLUMN price_per_unit TO price_per_kg;
  END IF;

  -- Fix quantity column (if user created available_qty_kg)
  IF EXISTS(SELECT * FROM information_schema.columns WHERE table_name = 'listings' AND column_name = 'available_qty_kg') THEN
    ALTER TABLE listings RENAME COLUMN available_qty_kg TO quantity_available;
  END IF;
END $$;

-- 3. Ensure 'price_per_kg' exists
ALTER TABLE listings ADD COLUMN IF NOT EXISTS price_per_kg numeric;

-- 4. Fix Permissions (RLS)
ALTER TABLE listings ENABLE ROW LEVEL SECURITY;

-- 5. Fix Storage Permissions
INSERT INTO storage.buckets (id, name, public) 
VALUES ('listing_images', 'listing_images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Authenticated Users Upload" ON storage.objects;
CREATE POLICY "Authenticated Users Upload"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK ( bucket_id = 'listing_images' );

DROP POLICY IF EXISTS "Public Access" ON storage.objects;
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING ( bucket_id = 'listing_images' );
