# CareGrid SA setup

## Local development

1. Install Node.js 20 or newer and run `npm install`.
2. Copy `.env.example` to `.env`.
3. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to the project URL and publishable/anon key from Supabase.
4. Run `npm run dev`.

The `.env` file is local-only and must not be committed.

## Supabase database

Apply migrations in `supabase/migrations/` through the Supabase CLI or the SQL editor. The migrations create the profile, resource, check-in, post, circle, membership, reply, bookmark, and report tables, triggers, account-deletion function, and RLS policies.

The peer-circle migration creates three initial circles. Users must join a circle before they can read its posts and replies or create new discussion content. Applying migrations does not delete existing community posts. Existing posts in the Night Shift Support, CHW Community, or Nursing categories are linked to the matching circle; other posts remain outside circles.

### Upgrading a database created from the early prototype

If the hosted `posts` table has `user_id`, `circle`, and `content` columns (instead of `author_id`, `category`, and `body`), the database was created from the early prototype schema. Run `supabase/scripts/upgrade_legacy_hosted_schema.sql` first, then every file in `supabase/migrations/` in filename order, in one SQL Editor run. The script keeps existing profiles, posts, resources, and bookmarks; replaces legacy RLS policies and `auth.users` triggers with the canonical ones; and stops without changes if the legacy `check_ins` table contains rows. It is safe to run more than once.
To populate the hosted project with demonstration content, run `supabase/seed_demo_data.sql` in the SQL editor after at least one user has registered and migrations are applied. The seed is idempotent and inserts published South African clinician-support resources, sample circle posts, and a sample reply.

### Protecting profile roles

For existing projects, apply `supabase/migrations/20261202150000_protect_profile_roles.sql` through the Supabase CLI or SQL Editor. Redeploying the frontend alone does not apply this database fix.

The trigger rejects role changes from browser-authenticated requests, including requests by app administrators, with a permission error. It also blocks inserting an `Admin` profile after deleting an existing profile. Normal profile edits and non-admin signup roles remain supported.

Role changes must use a trusted database operation: the SQL Editor (`postgres`) or a server-side service-role client. Never put a service-role key in a `VITE_*` variable or the browser. Review existing `Admin` profiles for unauthorized promotions; this migration prevents future promotions but does not identify or demote existing accounts automatically.

The regression cases in `supabase/tests/database/001_profile_role_security.test.sql` can be run with `supabase test db` against a configured local Supabase stack. They run in a transaction and roll back their test data.

## Authentication

In Supabase Authentication settings, add these redirect URLs:

- `http://localhost:5173/reset-password`
- `https://<production-host>/reset-password`

The production URL must use the exact deployed origin. Password recovery links are handled by `/reset-password`.

## Verification

```text
npm run check
npm run build
```

`npm run check` runs linting, TypeScript validation, secret scanning, and unit/component tests. Database policy tests require a running local Supabase stack.

## Deployment checklist

- Configure the two `VITE_SUPABASE_*` variables in the hosting provider.
- Apply all migrations in order.
- Configure the production password-reset redirect URL.
- Run the demo seed only for demo environments.
- Confirm RLS is enabled and verify that an authenticated user can only read or modify their own check-ins, bookmarks, profile, and reports.
