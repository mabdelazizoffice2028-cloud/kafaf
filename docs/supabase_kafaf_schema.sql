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
-- Multi-admin (2026-12-23): mirror of local admin_accounts/devices.
-- Passwords stay in Supabase Auth only; never store hashes here.
-- Sensitive actions require an email OTP confirmation first.
create table if not exists public.admin_accounts (
  id text primary key, auth_user_id uuid unique,
  name text not null default '', email text not null unique,
  role text not null default 'admin'
    check (role in ('owner','admin')),
  permissions text[] not null default '{}',
  is_active bool not null default true,
  must_change_password bool not null default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now());
create table if not exists public.admin_devices (
  id text primary key,
  admin_id text not null references public.admin_accounts(id)
    on delete cascade,
  install_id text not null, name text default '',
  status text not null default 'active'
    check (status in ('active','revoked','blocked')),
  trusted_until timestamptz,
  created_at timestamptz default now(),
  last_seen_at timestamptz default now(),
  unique (admin_id, install_id));
alter table public.admin_accounts enable row level security;
alter table public.admin_devices enable row level security;
-- Policies to add at link time: an authenticated admin may read
-- own row/devices; only role='owner' or 'admins' permission may
-- write admin_accounts/admin_devices, after email OTP step-up.
-- Light stats + cache version (2026-12-23): one number per week /
-- product, catalog version so phones skip re-downloading products.
alter table public.shop_settings
  add column if not exists catalog_version int default 0;
alter table public.products
  add column if not exists image_url text default '';
alter table public.coupons
  add column if not exists max_uses int default 0,
  add column if not exists used_count int default 0,
  add column if not exists expires_at date;
alter table public.reviews
  add column if not exists approved bool default false;
create table if not exists public.shop_stats (
  id text primary key, week text, product_id text,
  visits int default 0, views int default 0, orders int default 0,
  updated_at timestamptz default now());
alter table public.shop_stats enable row level security;
-- Policies at link time: anon may upsert counters only (or use an
-- increment RPC); owner/admin reads. Images: compressed in-app
-- (max 1024px JPEG) before upload, cached on customer phones.
-- Independent inventory register (2026-12-23): stock is recorded
-- here only, never in the product form. brought_total = جاب كذا,
-- remaining = باقي عنده كذا, units_per_pack = عدد كذا في العبوة.
create table if not exists public.inventory (
  id text primary key references public.products(id),
  brought_total numeric default 0, remaining numeric default 0,
  units_per_pack numeric default 0, unit text default '',
  pack_name text default '', updated_at timestamptz default now());
alter table public.inventory enable row level security;
-- Images are compressed/shrunk in-app (max 800px, JPEG 72) before
-- upload; image_url on products is optional only.
-- Admin-set limits live in shop_settings.settings_json:
-- maxProductImages (0 = unlimited), lowStockThreshold (0 = off).
-- product_images rows carry name/category/alt_text/size_bytes.
-- Orders deduct inventory only on admin confirmation.
