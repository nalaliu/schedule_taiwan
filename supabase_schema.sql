-- Schedule Taiwan: shared cloud database (run once in Supabase SQL Editor)
create table if not exists public.schedule_records (
  collection text not null check (collection in ('entries','projects','persons','holidays')),
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (collection, id)
);

alter table public.schedule_records enable row level security;

drop policy if exists "Authenticated team can read schedule" on public.schedule_records;
create policy "Authenticated team can read schedule"
on public.schedule_records for select to authenticated using (auth.uid() is not null);

drop policy if exists "Authenticated team can add schedule" on public.schedule_records;
create policy "Authenticated team can add schedule"
on public.schedule_records for insert to authenticated with check (auth.uid() is not null);

drop policy if exists "Authenticated team can update schedule" on public.schedule_records;
create policy "Authenticated team can update schedule"
on public.schedule_records for update to authenticated using (auth.uid() is not null) with check (auth.uid() is not null);

drop policy if exists "Authenticated team can delete schedule" on public.schedule_records;
create policy "Authenticated team can delete schedule"
on public.schedule_records for delete to authenticated using (auth.uid() is not null);

-- Enable Realtime notifications for live multi-user updates.
do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='schedule_records') then
    alter publication supabase_realtime add table public.schedule_records;
  end if;
end $$;

-- Initial schedule records are inserted by seed_schedule.sql.
