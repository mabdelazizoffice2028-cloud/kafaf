-- Kafaf Supabase schema (run ONLY when the Kafaf project is created
-- with kafaf.official.food@gmail.com; it is NOT created yet).
-- Model: owner -> people. Mustafa publishes products/offers/settings,
-- everyone pulls them. Buying/confirmation stays on WhatsApp; orders
-- here are a light copy for admin alert + tracking. No in-app payment.
-- Images: upload once (compressed in-app) to Storage, one named row
-- in product_images, many products/sizes reference image_id.
create table if not exists public.product_images (
  id text primary key, name text not null, url text not null,
  category text default '', alt_text text default '',
  created_at timestamptz default now());
create table if not exists public.products (
  id text primary key, category_id text, name_ar text, name_en text,
  desc_ar text, weight text, price numeric, old_price numeric,
  stock int default 0, is_active bool default true,
  is_featured bool default false, batch text, harvest text,
  image_id text references public.product_images(id),
  created_at timestamptz default now(), updated_at timestamptz default now());
create table if not exists public.shop_settings (
  id text primary key, data jsonb, updated_at timestamptz default now());
create table if not exists public.orders (
  id text primary key, customer_name text, phone text, address text,
  notes text, total numeric, status text, payment_method text,
  governorate text, zone_name text, delivery_type text,
  shipping_fee numeric, fee_min numeric, fee_max numeric,
  actual_shipping_fee numeric, items jsonb,
  created_at timestamptz default now());
create table if not exists public.customers (
  id text primary key, name text, phone text, address text, email text);
create table if not exists public.coupons (
  id text primary key, code text, discount_percent numeric,
  is_active bool default true);
create table if not exists public.loyalty (
  id text primary key, phone text, points int default 0);
create table if not exists public.reviews (
  id text primary key, product_id text, customer_name text,
  rating int, comment text, created_at timestamptz default now());
create table if not exists public.owner_security (
  id text primary key, trust_epoch int default 0,
  updated_at timestamptz default now());
-- Enable RLS and add policies per table before going live:
-- public read: products, product_images, shop_settings, coupons;
-- insert: orders, customers, reviews; owner-only writes via Auth.
