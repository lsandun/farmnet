-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- 1. PROFILES (Extends Supabase Auth)
-- Publicly visible profile information for every user
create table public.profiles (
  id uuid references auth.users on delete cascade not null primary key,
  username text unique,
  avatar_url text,
  full_name text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Enable Row Level Security (RLS)
alter table public.profiles enable row level security;

-- Policies for Profiles
create policy "Public profiles are viewable by everyone."
  on profiles for select
  using ( true );

create policy "Users can insert their own profile."
  on profiles for insert
  with check ( auth.uid() = id );

create policy "Users can update own profile."
  on profiles for update
  using ( auth.uid() = id );

-- 2. FARMERS (Role Table)
create table public.farmers (
  id uuid references public.profiles(id) on delete cascade not null primary key,
  farm_name text not null,
  location_address text not null,
  location_lat double precision, -- For maps later
  location_lng double precision,
  rating numeric default 0 check (rating >= 0 and rating <= 5),
  verified boolean default false,
  created_at timestamptz default now()
);

alter table public.farmers enable row level security;
-- (Add policies as needed, e.g., verified farmers visible to all)

-- 3. TRANSPORTERS (Role Table)
create table public.transporters (
  id uuid references public.profiles(id) on delete cascade not null primary key,
  vehicle_type text not null, -- e.g. "Truck 10T", "Pickup"
  capacity_kg numeric not null,
  license_plate text,
  is_available boolean default true,
  rating numeric default 0 check (rating >= 0 and rating <= 5),
  created_at timestamptz default now()
);

alter table public.transporters enable row level security;

-- 4. LISTINGS (Marketplace)
create table public.listings (
  id uuid default uuid_generate_v4() primary key,
  farmer_id uuid references public.farmers(id) on delete cascade not null,
  title text not null,
  description text,
  category text, -- e.g. "Vegetables", "Fruits"
  price_per_unit numeric not null,
  unit text not null, -- kg, ton
  quantity_available numeric not null,
  image_url text,
  is_active boolean default true,
  created_at timestamptz default now()
);

alter table public.listings enable row level security;

-- 5. TRANSPORT JOBS (Shared Load Support)
create table public.transport_jobs (
  id uuid default uuid_generate_v4() primary key,
  transporter_id uuid references public.transporters(id) on delete cascade not null,
  origin_address text not null,
  destination_address text not null,
  departure_time timestamptz not null,
  total_capacity_kg numeric not null,
  available_capacity_kg numeric not null, -- Key for "Shared Transport"
  status text default 'scheduled' check (status in ('scheduled', 'in_transit', 'completed', 'cancelled')),
  price_per_kg_km numeric, 
  created_at timestamptz default now()
);

alter table public.transport_jobs enable row level security;
