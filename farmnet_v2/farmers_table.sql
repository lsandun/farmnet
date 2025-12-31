-- Ensure the table exists
CREATE TABLE IF NOT EXISTS public.farmers (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Safely add columns if they don't exist
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'farmers' AND column_name = 'farm_name') THEN
        ALTER TABLE public.farmers ADD COLUMN farm_name TEXT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'farmers' AND column_name = 'about_farm') THEN
        ALTER TABLE public.farmers ADD COLUMN about_farm TEXT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'farmers' AND column_name = 'main_crops') THEN
        ALTER TABLE public.farmers ADD COLUMN main_crops TEXT;
    END IF;
END $$;

-- Enable RLS
ALTER TABLE public.farmers ENABLE ROW LEVEL SECURITY;

-- Policies (Drop and Recreate to ensure they are up to date)
DROP POLICY IF EXISTS "Farmers can insert/update their own data" ON public.farmers;
CREATE POLICY "Farmers can insert/update their own data"
ON public.farmers
FOR ALL
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "Anyone can read farmer data" ON public.farmers;
CREATE POLICY "Anyone can read farmer data"
ON public.farmers
FOR SELECT
TO authenticated
USING (true);
