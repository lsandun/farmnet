-- Allow farmers to update status of their orders
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'orders' AND policyname = 'Farmers can update status of their orders') THEN
        CREATE POLICY "Farmers can update status of their orders" ON public.orders
            FOR UPDATE USING (auth.uid() = farmer_id);
    END IF;
END $$;
