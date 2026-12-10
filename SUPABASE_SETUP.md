# VelaBet backend setup (demo-only)

## What is included
- `supabase/migrations/202612100001_velabet_demo_schema.sql`: Supabase Auth profile bootstrap, virtual-credit wallets, simulated rounds, simulated bets, and an append-only demo ledger.
- `admin.html`: visual admin-dashboard preview. Its buttons only change local preview state; it is not yet connected to a database or protected admin authentication.

## Connect a Supabase project
1. Create a Supabase project in your own account.
2. Open **SQL Editor** and run the migration file above.
3. In **Authentication → URL Configuration**, add your eventual GitHub Pages URL to the allowed redirect URLs.
4. Enable email sign-up and configure email confirmation.
5. Keep the project URL and public anon key for the browser integration step. Never put the Supabase service-role key in GitHub, HTML, JavaScript, or any browser bundle.
6. Admin roles must be assigned only through trusted Supabase server-side tooling using Auth `app_metadata`. Never let a user set their own admin role through editable profile metadata.

## Security boundary
- The SQL enables row-level security and does not grant browser clients write access to wallets, ledger entries, bets, or rounds.
- Balance changes and bet settlement must be implemented in authenticated server-side Edge Functions with validation, idempotency, and transaction-safe database operations before the app can perform even demo settlements.
- The current browser game remains a local simulation. The admin page is a mock-up, not a live control plane.
- Do not enable deposits, withdrawals, real-money bets, cash prizes, or live gambling. Any future real-money operation requires the appropriate South African regulatory/legal approvals and a reviewed compliance programme.

## Next integration step
Once the Supabase project exists, configure the client with its project URL and public anon key (these are public client settings, not secrets), then implement sign-up/sign-in, server-side virtual-credit actions, protected admin reads, and audited round controls. Test with separate player and admin accounts before publishing.
