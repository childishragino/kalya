-- ---------------------------------------------------------------------------
-- Wedding Planner — Supabase schema
-- Run once: Supabase dashboard -> SQL Editor -> New query -> paste -> Run.
-- Safe to re-run; it never drops your data.
-- ---------------------------------------------------------------------------

create extension if not exists "pgcrypto";

-- Plan-wide settings (single row).
create table if not exists wp_settings (
  id               int primary key default 1,
  plan_title       text not null default 'Our Wedding',
  couple_names     text not null default '',
  wedding_date     date,
  planning_started date not null default current_date,
  currency         text not null default '₹',
  budget_total     numeric(12,2) not null default 0,
  couple_photo     text,
  constraint wp_settings_singleton check (id = 1)
);

-- Events: Haldi, Shaadi, Reception... shown in the sidebar with an icon.
create table if not exists wp_events (
  id         uuid primary key default gen_random_uuid(),
  slug       text unique not null,
  name       text not null,
  icon       text not null default 'sparkle',
  event_date date,
  sort_order int  not null default 0,
  created_at timestamptz not null default now()
);

-- Planning sections: the tabs (Tasks, Bookings, Shopping...). Add your own.
-- kind drives the status vocabulary used by the board columns.
create table if not exists wp_sections (
  id         uuid primary key default gen_random_uuid(),
  slug       text unique not null,
  name       text not null,
  icon       text not null default 'check',
  kind       text not null default 'task',
  sort_order int  not null default 0,
  created_at timestamptz not null default now()
);

-- Every to-do, booking, purchase, vendor, guest and helper is an item.
create table if not exists wp_items (
  id         uuid primary key default gen_random_uuid(),
  section_id uuid not null references wp_sections(id) on delete cascade,
  event_id   uuid references wp_events(id) on delete set null,
  title      text not null,
  detail     text,
  status     text not null default 'todo',
  priority   text not null default 'medium',
  cost       numeric(12,2) not null default 0,   -- the full agreed price
  paid       numeric(12,2) not null default 0,   -- what has actually been paid
  qty        int not null default 1,
  due_date   date,
  assignee   text,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists wp_items_section_idx on wp_items (section_id);
create index if not exists wp_items_event_idx   on wp_items (event_id);

-- Attachments on items (photos, quotes, PDFs), stored inline as data: URIs.
create table if not exists wp_files (
  id         uuid primary key default gen_random_uuid(),
  item_id    uuid not null references wp_items(id) on delete cascade,
  name       text not null,
  mime       text,
  size       int  not null default 0,
  data       text not null,
  created_at timestamptz not null default now()
);

create index if not exists wp_files_item_idx on wp_files (item_id);

-- Older installs predate these columns; make re-runs bring them up to date.
alter table wp_settings add column if not exists couple_photo text;
alter table wp_items    add column if not exists paid numeric(12,2) not null default 0;

-- ---------------------------------------------------------------------------
-- Seed. Existing rows are left untouched.
-- ---------------------------------------------------------------------------
insert into wp_settings (id) values (1) on conflict (id) do nothing;

insert into wp_events (slug, name, icon, sort_order) values
  ('journey-there',   'Journey There',     'plane',    10),
  ('sangeet-mehendi', 'Sangeet & Mehendi', 'music',    20),
  ('haldi',           'Haldi',             'flower',   30),
  ('shaadi',          'Shaadi',            'rings',    40),
  ('reception',       'Reception',         'glass',    50),
  ('return-journey',  'Return Journey',    'suitcase', 60),
  ('gifts',           'Gifts',             'gift',     70),
  ('decor',           'Decor',             'sparkle',  80)
on conflict (slug) do nothing;

insert into wp_sections (slug, name, icon, kind, sort_order) values
  ('tasks',    'To-do List',  'check',    'task',     10),
  ('bookings', 'Bookings',    'calendar', 'booking',  20),
  ('shopping', 'Shopping',    'cart',     'shopping', 40),
  ('budget',   'Budget',      'wallet',   'budget',   50),
  ('vendors',  'Vendors',     'briefcase','vendor',   60),
  ('guests',   'Guests',      'users',    'guest',    70),
  ('team',     'Team',        'team',     'team',     80),
  ('calendar', 'Calendar',    'calendar', 'calendar', 90)
on conflict (slug) do nothing;

-- ---------------------------------------------------------------------------
-- Access. NOTE: this grants read+write to anyone holding the anon key, which
-- is embedded in the page. That is deliberate — family open the link and edit,
-- no sign-ups. Treat the URL as unlisted. README has the lock-down option.
-- ---------------------------------------------------------------------------
alter table wp_settings enable row level security;
alter table wp_events   enable row level security;
alter table wp_sections enable row level security;
alter table wp_items    enable row level security;
alter table wp_files    enable row level security;

drop policy if exists wp_settings_open on wp_settings;
drop policy if exists wp_events_open   on wp_events;
drop policy if exists wp_sections_open on wp_sections;
drop policy if exists wp_items_open    on wp_items;
drop policy if exists wp_files_open    on wp_files;

create policy wp_settings_open on wp_settings for all to anon, authenticated using (true) with check (true);
create policy wp_events_open   on wp_events   for all to anon, authenticated using (true) with check (true);
create policy wp_sections_open on wp_sections for all to anon, authenticated using (true) with check (true);
create policy wp_items_open    on wp_items    for all to anon, authenticated using (true) with check (true);
create policy wp_files_open    on wp_files    for all to anon, authenticated using (true) with check (true);

-- ---------------------------------------------------------------------------
-- Live sync: everyone with the page open sees edits as they happen.
-- ---------------------------------------------------------------------------
alter table wp_settings replica identity full;
alter table wp_events   replica identity full;
alter table wp_sections replica identity full;
alter table wp_items    replica identity full;
alter table wp_files    replica identity full;

do $$
begin
  begin execute 'alter publication supabase_realtime add table wp_settings'; exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table wp_events';   exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table wp_sections'; exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table wp_items';    exception when duplicate_object then null; end;
  begin execute 'alter publication supabase_realtime add table wp_files';    exception when duplicate_object then null; end;
end $$;
