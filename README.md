# Client Hub prototype

Open index.html to try the sample data. Select Casey Brooks to see an empty
client record. Assign a coach, submit a check-in, and watch the linked coach,
latest notes, count, and date rollup update. Try adding an older check-in to
verify that it changes the count without replacing the latest notes.

## Hosted sandbox

1. Create a dedicated Supabase project. Run the SQL in
   supabase/migrations/20261202000000_client_hub.sql using its SQL Editor.
2. Create a confirmed demo user under Authentication and disable public signups.
3. Grant the demo user access with this SQL, substituting the exact demo email.

   ~~~sql
   update auth.users
   set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb)
                           || '{"hub_demo":true}'::jsonb
   where email = 'demo@example.com';
   ~~~

4. Open the prototype over localhost or HTTPS. Under **Connect to a Supabase
   sandbox**, enter the project URL, publishable key, and demo credentials.
   The session is held in memory. Reconnect after refreshing.
5. Repeat the check-in walkthrough, reconnect, and verify that the changes persisted.

The prototype is limited to synthetic clients, coaches, and check-ins. A future
one-time Airtable import would retain source IDs, load the core records, resolve
links, and compare results against Airtable before cutover. The prototype has no
Airtable integration. Its demo access policy is for a shared scratch workspace
with synthetic records. Production needs its own staff and client access model.
