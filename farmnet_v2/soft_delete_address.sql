-- Add deleted_at column to user_addresses for soft delete
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'user_addresses' AND column_name = 'deleted_at') THEN
        ALTER TABLE public.user_addresses ADD COLUMN deleted_at timestamp with time zone;
    END IF;
END $$;
