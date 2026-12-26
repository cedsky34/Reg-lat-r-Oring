# Regülatör Montaj Kayıtları

Static site: GitHub Pages. Authentication and data access: Supabase Auth + Postgres RLS.

## Initial setup

1. In Authentication > Settings, turn **off** public sign-ups. Without this, anyone could create an account and read the shared records.
2. In Supabase SQL Editor, run `supabase-setup.sql` from the repository root. It removes the old public write/delete policies and applies authenticated RLS.
3. In Authentication > Users, create the first user with email `admin@users.regulator.invalid`, set a new strong password, and confirm the user. Copy its UUID.
4. In SQL Editor, grant that first user the administrator role:

   ```sql
   insert into public.user_roles (user_id, role)
   values ('PASTE_ADMIN_USER_UUID', 'admin')
   on conflict (user_id) do update set role = 'admin';
   ```

5. If old records exist, assign them to the administrator (replace the UUID):

   ```sql
   update public.kayitlar set owner_id = 'PASTE_ADMIN_USER_UUID' where owner_id is null;
   update public.oring set owner_id = 'PASTE_ADMIN_USER_UUID' where owner_id is null;
   ```

6. Deploy `supabase/functions/admin-create-user/index.ts` as the `admin-create-user` Edge Function. Keep JWT verification enabled. Supabase supplies its URL, anon key, and service-role key to deployed functions; never add the service-role key to the site. If the service-role secret is not present in Edge Function secrets, add it there directly from Supabase; do not send it in chat or commit it.
7. In Project Settings > API > Data API, expose the `public` schema.
8. Publish the repository's `index.html` with GitHub Pages.

Sign-in accepts usernames. They are mapped internally to `username@users.regulator.invalid`; users do not need a real email address. Only an authenticated administrator can create accounts. All authenticated users can read records; each user can edit their own records; deletion requires the administrator role.

The static site's publishable/anon key is public by design. Database security relies on RLS; the service-role key must remain server-side.

The previous demo password was embedded in the public static source and must be treated as exposed. Do not reuse it for the new administrator account or anywhere else.
