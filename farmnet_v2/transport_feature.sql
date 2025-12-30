-- 1. Add Transporter Columns to ORDERS table
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'transporter_id') THEN
        ALTER TABLE public.orders ADD COLUMN transporter_id uuid references auth.users(id);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'delivery_status') THEN
        ALTER TABLE public.orders ADD COLUMN delivery_status text default 'pending_pickup' 
        CHECK (delivery_status IN ('pending_pickup', 'in_transit', 'delivered'));
    END IF;
END $$;

-- 2. RLS Policies for Transporters

-- Allow authenticated users (potential transporters) to view OPEN jobs
-- Logic: Order is 'accepted' by farmer AND has no transporter yet.
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'orders' AND policyname = 'Transporters can view available jobs') THEN
        CREATE POLICY "Transporters can view available jobs" ON public.orders
            FOR SELECT USING (
                status = 'accepted' AND 
                transporter_id IS NULL
            );
    END IF;

    -- Allow transporters to view their OWN jobs
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'orders' AND policyname = 'Transporters can view their jobs') THEN
        CREATE POLICY "Transporters can view their jobs" ON public.orders
            FOR SELECT USING (transporter_id = auth.uid());
    END IF;

    -- Allow transporters to UPDATE their OWN jobs (e.g., mark as delivered)
    -- AND also allow them to "claim" a job (UPDATE where transporter_id is null)
    -- Ideally, we split this, but for simplicity:
    
    -- Policy to CLAIM a job: Update if status is accepted and transporter_id is null
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'orders' AND policyname = 'Transporters can accept jobs') THEN
        CREATE POLICY "Transporters can accept jobs" ON public.orders
            FOR UPDATE USING (
                status = 'accepted' AND transporter_id IS NULL
            )
            WITH CHECK (
                transporter_id = auth.uid()
            );
    END IF;

    -- Policy to UPDATE status of claimed jobs
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'orders' AND policyname = 'Transporters can update their jobs') THEN
        CREATE POLICY "Transporters can update their jobs" ON public.orders
            FOR UPDATE USING (transporter_id = auth.uid());
    END IF;

END $$;
