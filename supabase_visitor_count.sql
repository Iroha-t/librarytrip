-- 図書館ごとの訪問者数を返す関数。Supabase の SQL Editor で実行する。
-- 他の人の記録そのものは読めないまま、人数だけを取り出せるようにする。
create or replace function library_visitor_count(p_stable_key text)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select count(distinct device_id)
  from public.visited_libraries
  where stable_key = p_stable_key;
$$;

revoke all on function library_visitor_count(text) from public, anon;
grant execute on function library_visitor_count(text) to authenticated;
