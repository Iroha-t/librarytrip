-- レビューの通報を保存するテーブル。Supabase の SQL Editor で1回だけ実行する。
create table if not exists review_reports (
  id uuid primary key default gen_random_uuid(),
  review_id uuid not null,
  reporter_device_id text not null,
  reason text not null,
  created_at timestamptz not null default now()
);

alter table review_reports enable row level security;

-- アプリからは「通報を送る」ことだけできる（他の人の通報は読めない）
create policy "anyone can report"
  on review_reports for insert
  to anon, authenticated
  with check (true);
