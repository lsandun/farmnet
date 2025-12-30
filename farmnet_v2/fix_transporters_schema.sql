-- Fix missing columns in TRANSPORTERS table
-- This handles cases where the table was created by an older script without these columns.

DO $$ 
BEGIN
    -- 1. Add 'updated_at' if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'transporters' AND column_name = 'updated_at') THEN
        ALTER TABLE public.transporters ADD COLUMN updated_at timestamp with time zone;
    END IF;

    -- 2. Add 'created_at' if missing (good practice)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'transporters' AND column_name = 'created_at') THEN
        ALTER TABLE public.transporters ADD COLUMN created_at timestamp with time zone default timezone('utc'::text, now()) not null;
    END IF;

     -- 3. Add 'preferred_districts' if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'transporters' AND column_name = 'preferred_districts') THEN
        ALTER TABLE public.transporters ADD COLUMN preferred_districts text[];
    END IF;
    
    -- 4. Add 'vehicle_type_id' if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'transporters' AND column_name = 'vehicle_type_id') THEN
        ALTER TABLE public.transporters ADD COLUMN vehicle_type_id bigint REFERENCES public.vehicle_types(id);
    END IF;

    -- 5. Add 'vehicle_number' if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'transporters' AND column_name = 'vehicle_number') THEN
         ALTER TABLE public.transporters ADD COLUMN vehicle_number text;
    END IF;

END $$;

-- Force schema cache reload just in case (Supabase usually handles this but good to trigger a change)
NOTIFY pgrst, 'reload schema';
