-- Fix missing payment_method column in ORDERS table
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'orders' AND column_name = 'payment_method') THEN
        ALTER TABLE public.orders ADD COLUMN payment_method text default 'Cash on Delivery';
    END IF;
END $$;

-- Update the RPC function to ensure it uses the new column (Just in case)
CREATE OR REPLACE FUNCTION public.place_order(
    p_listing_id bigint,
    p_qty numeric,
    p_address_id bigint,
    p_payment_method text
)
RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    v_listing record;
    v_total_price numeric;
    v_order_id bigint;
    v_buyer_id uuid;
BEGIN
    v_buyer_id := auth.uid();
    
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
        payment_method,
        status
    ) VALUES (
        v_buyer_id,
        v_listing.farmer_id,
        p_listing_id,
        p_qty,
        v_total_price,
        p_address_id,
        p_payment_method,
        'pending'
    ) RETURNING id INTO v_order_id;

    RETURN v_order_id;
END;
$$;
