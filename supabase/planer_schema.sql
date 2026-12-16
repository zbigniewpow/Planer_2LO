-- Schemat bazy Planera (projekt Supabase matura-informatyka-trener, schemat "planer").
-- Odczyt publiczny, zapis tylko dla kont z tabeli planer.admins.
-- Schemat "planer" musi być dodany w Supabase: Integrations > Data API > Settings > Exposed schemas.
create schema if not exists planer;
create table planer.admins (user_id uuid primary key references auth.users(id) on delete cascade, created_at timestamptz not null default now());
create table planer.classes (id uuid primary key default gen_random_uuid(), name text not null unique, created_at timestamptz not null default now());
create table planer.teachers (id uuid primary key default gen_random_uuid(), name text not null unique, created_at timestamptz not null default now());
create table planer.classrooms (id uuid primary key default gen_random_uuid(), name text not null unique, created_at timestamptz not null default now());
create table planer.subjects (id uuid primary key default gen_random_uuid(), name text not null unique, created_at timestamptz not null default now());
create table planer.lessons (
  id uuid primary key default gen_random_uuid(),
  day_of_week smallint not null check (day_of_week between 1 and 5),
  lesson_hour smallint not null check (lesson_hour between 0 and 8),
  class_id uuid not null references planer.classes(id) on delete cascade,
  teacher_id uuid references planer.teachers(id) on delete set null,
  classroom_id uuid references planer.classrooms(id) on delete set null,
  subject text not null,
  group_name text,
  created_at timestamptz not null default now()
);
create index lessons_class_idx on planer.lessons(class_id);
create index lessons_teacher_idx on planer.lessons(teacher_id);
create index lessons_classroom_idx on planer.lessons(classroom_id);
create index lessons_slot_idx on planer.lessons(day_of_week, lesson_hour);
create or replace function planer.is_admin() returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from planer.admins a where a.user_id = (select auth.uid()));
$$;
grant usage on schema planer to anon, authenticated, service_role;
grant select on planer.classes, planer.teachers, planer.classrooms, planer.subjects, planer.lessons to anon, authenticated;
grant insert, update, delete on planer.classes, planer.teachers, planer.classrooms, planer.subjects, planer.lessons to authenticated;
grant all on all tables in schema planer to service_role;
revoke execute on function planer.is_admin() from anon, public;
grant execute on function planer.is_admin() to authenticated;
alter table planer.admins enable row level security;
alter table planer.classes enable row level security;
alter table planer.teachers enable row level security;
alter table planer.classrooms enable row level security;
alter table planer.subjects enable row level security;
alter table planer.lessons enable row level security;
do $$ declare t text; begin
  foreach t in array array['classes','teachers','classrooms','subjects','lessons'] loop
    execute format('create policy "public read" on planer.%I for select to anon, authenticated using (true)', t);
    execute format('create policy "admin insert" on planer.%I for insert to authenticated with check ((select planer.is_admin()))', t);
    execute format('create policy "admin update" on planer.%I for update to authenticated using ((select planer.is_admin())) with check ((select planer.is_admin()))', t);
    execute format('create policy "admin delete" on planer.%I for delete to authenticated using ((select planer.is_admin()))', t);
  end loop;
end $$;
alter publication supabase_realtime add table planer.lessons;
-- Nowy admin: insert into planer.admins(user_id) select id from auth.users where email = '...';
