-- Kafaf image library (run when the Kafaf Supabase project is linked).
-- Upload each photo ONCE to Storage, keep one row here, and let many
-- products/sizes reference it: no duplicate uploads, minimal quota.
create table if not exists public.product_images (
  id text primary key,
  name text not null,
  url text not null,
  created_at timestamptz default now()
);
alter table public.products
  add column if not exists image_id text
  references public.product_images(id);
alter table public.product_images enable row level security;
create policy "public read product_images" on public.product_images
  for select using (true);
