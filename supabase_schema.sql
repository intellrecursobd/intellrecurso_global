create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'admin',
  created_at timestamptz not null default now()
);

create table if not exists public.cms_content (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.leads (
  id text primary key,
  data jsonb not null,
  status text not null default 'Nurture',
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.cms_content enable row level security;
alter table public.leads enable row level security;

create policy "Public can read CMS content"
on public.cms_content for select
to anon, authenticated
using (true);

create policy "Admins can manage CMS content"
on public.cms_content for all
to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "Public can submit leads"
on public.leads for insert
to anon, authenticated
with check (true);

create policy "Admins can read leads"
on public.leads for select
to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

create policy "Admins can manage leads"
on public.leads for update, delete
to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));
