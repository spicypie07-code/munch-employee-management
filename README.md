# Munch Bakery Employee Management — build 1

## Included
- `index.html`: responsive read-only directory preview populated with the 30 employee records supplied in the conversation.
- `data/employees.json`: same non-sensitive roster data.
- `supabase/schema.sql`: initial Supabase schema and server-side privacy-safe public read RPC.

## Important status
This is a source package and local preview, not a live deployment. No GitHub repository or Supabase project has been connected or deployed. The preview contains no contact numbers or Iqama numbers. It is not an admin system and does not persist edits.

## Roster rules applied
- Jeddah Factory: 21 records.
- Riyadh Factory: 9 records.
- Character Cake Maker: 10 records, Jeddah only; none in Riyadh.
- Removed 3247 (Cortez Garwin) and 9141 (Rafael Nofies Tagel).
- Kept 9182 (Md Siam), nationality Bangladeshi.
- Kept 20173 (Alvin Arceo Dungca) as requested.
- 3131 joining date was entered as `26/05/20211`; date left blank pending confirmation.
- Riyadh serial number 6 was not fabricated.

## Next setup steps
1. Create a Supabase project.
2. Run `supabase/schema.sql` in the SQL Editor.
3. Configure Supabase Auth for the admin allow-list email `spicypie07@gmail.com`; do not expose service-role keys in browser code.
4. Import the employee records through a secured admin-only import path.
5. Build/verify admin CRUD, import/export, reports, profile editing, and privacy controls against the database.
6. Deploy the frontend to the selected GitHub repository / hosting target.

The SQL is a starting schema. Before production use, test RLS and RPC behaviour with anon and admin accounts, and add audit logging, validation, rate limiting, and backups.
