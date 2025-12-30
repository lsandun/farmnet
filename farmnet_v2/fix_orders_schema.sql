-- Fix missing columns in ORDERS table
DO $$ 
BEGIN
    -- 1. Add delivery_address_id if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'delivery_address_id') THEN
        ALTER TABLE public.orders ADD COLUMN delivery_address_id bigint references public.user_addresses(id);
    END IF;

    -- 2. Add total_price if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'total_price') THEN
        ALTER TABLE public.orders ADD COLUMN total_price numeric;
    END IF;

    -- 3. Add quantity_kg if it doesn't exist
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'quantity_kg') THEN
        ALTER TABLE public.orders ADD COLUMN quantity_kg numeric;
    END IF;
    
    -- 4. Add status check constraint if not present (dropping old default or check might be complex, so we assume simplicity)
    -- This part is just to ensure the column exists
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'status') THEN
        ALTER TABLE public.orders ADD COLUMN status text default 'pending';
    END IF;
END $$;

-- Re-run the RPC function to ensure it maps correctly to the (now fixed) table.
CREATE OR REPLACE FUNCTION public.place_order(
    p_listing_id bigint,
    p_qty numeric,
    p_address_id bigint
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_listing record;
    v_total_price numeric;
    v_order_id bigint;
BEGIN
    -- 1. Fetch Listing & Lock Row
    SELECT * INTO v_listing
    FROM public.listings
    WHERE id = p_listing_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Listing not found';
    END IF;

    -- 2. Check Stock
    IF v_listing.available_qty_kg < p_qty THEN
         RAISE EXCEPTION 'Insufficient stock. Available: %, Requested: %', v_listing.available_qty_kg, p_qty;
    END IF;

    -- 3. Calculate Price
    v_total_price := v_listing.price_per_kg * p_qty;

    -- 4. Deduct Stock
    UPDATE public.listings
    SET available_qty_kg = available_qty_kg - p_qty
    WHERE id = p_listing_id;

    -- 5. Insert Order
    INSERT INTO public.orders (
        buyer_id,
        farmer_id,
        listing_id,
        quantity_kg,
        total_price,
        delivery_address_id,
        status
    ) VALUES (
        auth.uid(),
        v_listing.farmer_id,
        p_listing_id,
        p_qty,
        v_total_price,
        p_address_id,
        'pending'
    ) RETURNING id INTO v_order_id;

    RETURN v_order_id;
END;
$$;
