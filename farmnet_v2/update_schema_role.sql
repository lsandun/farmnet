-- Add role column to profiles table
alter table public.profiles 
add column if not exists role text check (role in ('farmer', 'buyer', 'transporter'));

-- Policy update: User can update their own profile role
CREATE POLICY "Users can update their own profile role" 
ON profiles FOR UPDATE 
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);
