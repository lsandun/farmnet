-- 1. Create the 'listing_images' bucket if it doesn't exist
INSERT INTO storage.buckets (id, name, public) 
VALUES ('listing_images', 'listing_images', true)
ON CONFLICT (id) DO NOTHING;

-- 2. Allow Public Read Access (Anyone can view images)
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING ( bucket_id = 'listing_images' );

-- 3. Allow Authenticated Users to Upload Images
CREATE POLICY "Authenticated Users Upload"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK ( bucket_id = 'listing_images' );

-- 4. Allow Users to Update/Delete their own images
CREATE POLICY "Users Update Own Images"
ON storage.objects FOR UPDATE
TO authenticated
USING ( bucket_id = 'listing_images' AND auth.uid() = owner );

CREATE POLICY "Users Delete Own Images"
ON storage.objects FOR DELETE
TO authenticated
USING ( bucket_id = 'listing_images' AND auth.uid() = owner );
