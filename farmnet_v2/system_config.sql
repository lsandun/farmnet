-- Create system_settings table if it doesn't exist
CREATE TABLE IF NOT EXISTS public.system_settings (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL,
    description TEXT
);

-- Enable RLS
ALTER TABLE public.system_settings ENABLE ROW LEVEL SECURITY;

-- Drop Policy if it exists to avoid errors on re-run
DROP POLICY IF EXISTS "Allow read access for all authenticated users" ON public.system_settings;

-- Create Policy for Read Access (All authenticated users can read)
CREATE POLICY "Allow read access for all authenticated users"
ON public.system_settings
FOR SELECT
TO authenticated
USING (true);

-- Seed Data (Upsert to avoid duplicates/errors)
INSERT INTO public.system_settings (key, value, description)
VALUES 
    ('terms_text', 'Welcome to FarmNet. By using this app, you agree to facilitate fair trade between Farmers and Buyers, ensuring timely payments and quality produce. Transporters are expected to adhere to safety standards. Abuse of the platform may result in suspension.', 'Terms and Conditions text displayed in the app'),
    ('app_version', '1.0.0', 'Current version of the application'),
    ('support_phone', '0783614880', 'Customer support contact number')
ON CONFLICT (key) DO UPDATE 
SET value = EXCLUDED.value, description = EXCLUDED.description;
