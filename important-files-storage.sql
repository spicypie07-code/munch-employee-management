-- Run this once in Supabase Dashboard → SQL Editor → New query → Run.
-- Creates the public Munch shared-files bucket.
-- Anyone can list/view/download these files; only the authorised Munch admin can upload or manage them.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'munch-public-files',
  'munch-public-files',
  true,
  26214400,
  array[
    'application/pdf',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'text/csv',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation'
  ]::text[]
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can view Munch shared files" on storage.objects;
create policy "Public can view Munch shared files"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'munch-public-files');

drop policy if exists "Munch admin manages shared files" on storage.objects;
create policy "Munch admin manages shared files"
on storage.objects for all
to authenticated
using (bucket_id = 'munch-public-files' and public.is_munch_admin())
with check (bucket_id = 'munch-public-files' and public.is_munch_admin());
