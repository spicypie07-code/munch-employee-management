/* Private Admin Files storage. Run once in Supabase SQL Editor after deploying the dashboard update. */
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'munch-private-admin-files',
  'munch-private-admin-files',
  false,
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
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Munch admin reads private files" on storage.objects;
create policy "Munch admin reads private files"
on storage.objects for select
to authenticated
using (bucket_id = 'munch-private-admin-files' and public.is_munch_admin());

drop policy if exists "Munch admin uploads private files" on storage.objects;
create policy "Munch admin uploads private files"
on storage.objects for insert
to authenticated
with check (bucket_id = 'munch-private-admin-files' and public.is_munch_admin());

drop policy if exists "Munch admin updates private files" on storage.objects;
create policy "Munch admin updates private files"
on storage.objects for update
to authenticated
using (bucket_id = 'munch-private-admin-files' and public.is_munch_admin())
with check (bucket_id = 'munch-private-admin-files' and public.is_munch_admin());

drop policy if exists "Munch admin deletes private files" on storage.objects;
create policy "Munch admin deletes private files"
on storage.objects for delete
to authenticated
using (bucket_id = 'munch-private-admin-files' and public.is_munch_admin());
