-- 1. Remove old image_url column
ALTER TABLE listings DROP COLUMN IF EXISTS image_url;

-- 2. Add new image_urls column (Array of Text)
ALTER TABLE listings ADD COLUMN image_urls text[]; 
