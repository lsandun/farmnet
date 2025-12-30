-- Fix relationships for 'orders' table to allow embedding 'profiles'

-- 1. Drop existing constraints if they reference auth.users directly
ALTER TABLE public.orders 
  DROP CONSTRAINT IF EXISTS orders_buyer_id_fkey,
  DROP CONSTRAINT IF EXISTS orders_farmer_id_fkey;

-- 2. Add foreign key constraints to public.profiles
-- This allows Postgrest to detect the relationship: orders.buyer_id -> profiles.id
ALTER TABLE public.orders
  ADD CONSTRAINT orders_buyer_id_fkey 
  FOREIGN KEY (buyer_id) 
  REFERENCES public.profiles(id);

ALTER TABLE public.orders
  ADD CONSTRAINT orders_farmer_id_fkey 
  FOREIGN KEY (farmer_id) 
  REFERENCES public.profiles(id);

-- 3. Update the RPC function to ensure it still works (No changes needed strictly if types align, but good to be safe)
-- The RPC just inserts UUIDs, so as long as those UUIDs exist in 'profiles', it works.
-- Note: A user must have a profile created to place an order now. This is a good requirement.
