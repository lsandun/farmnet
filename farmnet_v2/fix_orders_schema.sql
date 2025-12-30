-- Fix missing columns in ORDERS table
-- The 'orders' table is missing 'updated_at' which causes errors when update() is called with updated_at timestamp.

DO $$ 
BEGIN
    -- 1. Add 'updated_at' if missing
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'updated_at') THEN
        ALTER TABLE public.orders ADD COLUMN updated_at timestamp with time zone;
    END IF;

    -- 2. Add 'transport_fee' if missing (Validation)
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'transport_fee') THEN
        ALTER TABLE public.orders ADD COLUMN transport_fee numeric default 0;
    END IF;

END $$;

-- Force schema cache reload
NOTIFY pgrst, 'reload schema';
