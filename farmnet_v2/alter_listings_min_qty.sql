-- Add min_order_qty_kg column to listings table
alter table listings 
add column if not exists min_order_qty_kg numeric default 1.0;
