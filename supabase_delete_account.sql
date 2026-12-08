-- 自分のアカウントと記録をまとめて削除する関数。Supabase の SQL Editor で実行する。
-- 呼び出した本人の分だけを消す。
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid text := (select auth.uid())::text;
begin
  if uid is null then
    raise exception 'not signed in';
  end if;

  delete from public.review_reports
    where reporter_device_id = uid
       or review_id in (select id from public.reviews where device_id::text = uid);
  delete from public.reviews where device_id::text = uid;
  delete from public.visited_libraries where device_id::text = uid;
  delete from public.wishlist_libraries where device_id::text = uid;
  delete from auth.users where id::text = uid;
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
