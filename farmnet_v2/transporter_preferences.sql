-- 1. Create TRANSPORTERS table (Profile Details)
CREATE TABLE IF NOT EXISTS public.transporters (
    id uuid references auth.users(id) on delete cascade primary key,
    vehicle_type text,         -- e.g. Lorry, Van
    vehicle_number text,       -- e.g. ABC-1234
    max_capacity_kg numeric,   -- e.g. 1000
    preferred_districts text[], -- Array of strings e.g. ['Colombo', 'Galle']
    is_available boolean default true,
    updated_at timestamp with time zone,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. Enable RLS
ALTER TABLE public.transporters ENABLE ROW LEVEL SECURITY;

-- 3. RLS Policies
DO $$ 
BEGIN
    -- View policies
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'transporters' AND policyname = 'Public can view transporter profiles') THEN
        CREATE POLICY "Public can view transporter profiles" ON public.transporters
            FOR SELECT USING (true);
    END IF;

    -- Insert policies (Users can create their own profile)
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'transporters' AND policyname = 'Users can create their own transporter profile') THEN
        CREATE POLICY "Users can create their own transporter profile" ON public.transporters
            FOR INSERT WITH CHECK (auth.uid() = id);
    END IF;

    -- Update policies (Users can update their own profile)
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'transporters' AND policyname = 'Users can update their own transporter profile') THEN
        CREATE POLICY "Users can update their own transporter profile" ON public.transporters
            FOR UPDATE USING (auth.uid() = id);
    END IF;
END $$;
