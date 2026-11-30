-- Public bucket for reptile photos. Run once on the Supabase project:
--   npx supabase db query --remote=<project-ref> -f supabase/storage.sql

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('reptiles', 'reptiles', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

-- The app signs in with Firebase, not Supabase Auth, so uploads arrive as `anon`.
-- Allow only new files in this bucket: no listing, overwriting or deleting.
-- The bucket limits above (5 MB, images only) bound what anyone can upload.
drop policy if exists "reptile photos: anon upload" on storage.objects;
create policy "reptile photos: anon upload"
on storage.objects for insert to anon
with check (bucket_id = 'reptiles');
