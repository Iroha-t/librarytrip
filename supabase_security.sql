-- 「自分のデータは自分だけが操作できる」にする設定。Supabase の SQL Editor で実行する。

-- 古いルールを全部消す（データは消えない）
do $$
declare p record;
begin
  for p in select tablename, policyname from pg_policies
           where schemaname = 'public'
             and tablename in ('visited_libraries', 'wishlist_libraries', 'reviews', 'review_reports')
  loop
    execute format('drop policy %I on public.%I', p.policyname, p.tablename);
  end loop;
end $$;

alter table visited_libraries enable row level security;
alter table wishlist_libraries enable row level security;
alter table reviews enable row level security;
alter table review_reports enable row level security;

create policy "own visited" on visited_libraries for all to authenticated
  using (device_id::text = (select auth.uid())::text)
  with check (device_id::text = (select auth.uid())::text);

create policy "own wishlist" on wishlist_libraries for all to authenticated
  using (device_id::text = (select auth.uid())::text)
  with check (device_id::text = (select auth.uid())::text);

-- レビューは、公開のものは誰でも読める。非公開は本人だけ
create policy "read public or own reviews" on reviews for select to authenticated
  using (is_public or device_id::text = (select auth.uid())::text);
create policy "insert own review" on reviews for insert to authenticated
  with check (device_id::text = (select auth.uid())::text);
create policy "update own review" on reviews for update to authenticated
  using (device_id::text = (select auth.uid())::text)
  with check (device_id::text = (select auth.uid())::text);
create policy "delete own review" on reviews for delete to authenticated
  using (device_id::text = (select auth.uid())::text);

create policy "report as myself" on review_reports for insert to authenticated
  with check (reporter_device_id = (select auth.uid())::text);

-- 結果の確認（8行出ればOK）
select tablename, policyname, cmd from pg_policies where schemaname = 'public' order by tablename, cmd;
