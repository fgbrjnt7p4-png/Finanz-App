begin;
create or replace function public.deletion_cascade_ready()
returns boolean language sql security definer set search_path = ''
as $$
 select exists (
 select 1 from pg_catalog.pg_constraint c
 where c.contype='f' and c.convalidated and c.confdeltype='c'
 and c.conrelid=pg_catalog.to_regclass('public.finance_backups')
 and c.confrelid=pg_catalog.to_regclass('auth.users')
 and c.conkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=c.conrelid and attname='user_id' and not attisdropped)]
 and c.confkey=array[(select attnum from pg_catalog.pg_attribute where attrelid=c.confrelid and attname='id' and not attisdropped)]
 );
$$;
revoke all on function public.deletion_cascade_ready() from public, anon, authenticated;
grant execute on function public.deletion_cascade_ready() to service_role;
commit;
