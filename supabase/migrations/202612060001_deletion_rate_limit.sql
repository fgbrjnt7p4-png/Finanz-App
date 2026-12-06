begin;
create schema if not exists private;
create table if not exists private.deletion_attempts (
 user_id uuid primary key references auth.users(id) on delete cascade,
 window_start timestamptz not null,
 attempts integer not null check (attempts > 0)
);
alter table private.deletion_attempts enable row level security;
revoke all on private.deletion_attempts from public, anon, authenticated;
create or replace function public.consume_deletion_attempt(p_user_id uuid)
returns boolean language plpgsql security definer set search_path = ''
as $$
declare n integer;
begin
 insert into private.deletion_attempts as a (user_id,window_start,attempts)
 values (p_user_id,statement_timestamp(),1)
 on conflict (user_id) do update set
 attempts=case when a.window_start <= statement_timestamp()-interval '15 minutes' then 1 else least(a.attempts+1,6) end,
 window_start=case when a.window_start <= statement_timestamp()-interval '15 minutes' then statement_timestamp() else a.window_start end
 returning attempts into n;
 return n<=5;
end;
$$;
revoke all on function public.consume_deletion_attempt(uuid) from public, anon, authenticated;
grant execute on function public.consume_deletion_attempt(uuid) to service_role;
commit;
