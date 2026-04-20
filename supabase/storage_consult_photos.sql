-- Virtual consult uploads (public URLs in app). Run after schema.sql in SQL Editor.

INSERT INTO storage.buckets (id, name, "public")
VALUES ('consult-photos', 'consult-photos', TRUE)
ON CONFLICT (id) DO UPDATE SET "public" = EXCLUDED."public";

DROP POLICY IF EXISTS "consult_photos_public_read" ON storage.objects;
CREATE POLICY "consult_photos_public_read"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'consult-photos');

DROP POLICY IF EXISTS "consult_photos_authenticated_insert_own" ON storage.objects;
CREATE POLICY "consult_photos_authenticated_insert_own"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'consult-photos'
    AND split_part(name, '/', 1) = auth.uid()::text
  );

DROP POLICY IF EXISTS "consult_photos_authenticated_update_own" ON storage.objects;
CREATE POLICY "consult_photos_authenticated_update_own"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'consult-photos'
    AND split_part(name, '/', 1) = auth.uid()::text
  );

DROP POLICY IF EXISTS "consult_photos_authenticated_delete_own" ON storage.objects;
CREATE POLICY "consult_photos_authenticated_delete_own"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'consult-photos'
    AND split_part(name, '/', 1) = auth.uid()::text
  );
