-- Schema and table
-- Schema and table

create table if not exists tipos (
  id bigserial primary key,
  tipo varchar(64) not null,
  nombre varchar(200) not null,
  descripcion text,
  promt text,
  owner uuid,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Roles table
create table if not exists roles (
  id bigserial primary key,
  user_id uuid references auth.users(id) on delete cascade,
  role varchar(50) not null,
  created_at timestamptz default now()
);

-- helper function
create or replace function public.is_admin(uid uuid) returns boolean language sql stable as $$
  select exists(select 1 from accesos.roles r where r.user_id = uid and r.role = 'admin');
$$;

alter table tipos enable row level security;

create policy select_authenticated on tipos
  for select
  using (auth.role() = 'authenticated');

create policy insert_authenticated on tipos
  for insert
  with check (auth.role() = 'authenticated' and (owner = auth.uid() OR owner is null));

create policy update_owner_or_admin on tipos
  for update
  using (public.is_admin(auth.uid()) OR owner = auth.uid());

create policy delete_admins on tipos
  for delete
  using (public.is_admin(auth.uid()));







/*
GRANT USAGE ON SCHEMA promp TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA promp TO anon, authenticated, service_role;
GRANT ALL ON ALL ROUTINES IN SCHEMA promp TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA promp TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA promp GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA promp GRANT ALL ON ROUTINES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA promp GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;

GRANT USAGE ON SCHEMA accesos TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA accesos TO anon, authenticated, service_role;
GRANT ALL ON ALL ROUTINES IN SCHEMA accesos TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA accesos TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA accesos GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA accesos GRANT ALL ON ROUTINES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA accesos GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;


create schema if not exists promp;

create table if not exists promp.tipos (
  id bigserial primary key,
  tipo varchar(64) not null,
  nombre varchar(200) not null,
  descripcion text,
  promt text,
  owner uuid,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create schema if not exists accesos;
-- Roles table
create table if not exists accesos.roles (
  id bigserial primary key,
  user_id uuid references auth.users(id) on delete cascade,
  role varchar(50) not null,
  created_at timestamptz default now()
);

-- helper function
create or replace function public.is_admin(uid uuid) returns boolean language sql stable as $$
  select exists(select 1 from accesos.roles r where r.user_id = uid and r.role = 'admin');
$$;

alter table promp.tipos enable row level security;

create policy select_authenticated on promp.tipos
  for select
  using (auth.role() = 'authenticated');

create policy insert_authenticated on promp.tipos
  for insert
  with check (auth.role() = 'authenticated' and (owner = auth.uid() OR owner is null));

create policy update_owner_or_admin on promp.tipos
  for update
  using (public.is_admin(auth.uid()) OR owner = auth.uid());

create policy delete_admins on promp.tipos
  for delete
  using (public.is_admin(auth.uid()));

*/

---- app_base - 1qaz@wsx