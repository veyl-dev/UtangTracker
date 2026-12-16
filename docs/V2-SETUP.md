# UtangTracker V2

Mobile-first sari-sari store utang tracker. V2 keeps local-first/offline V1 records and adds store settings, GCash QR, monthly PDF reports, quick items, reminder groups, customer share links, and Supabase cloud backup.

## Supabase project

Project: `UtangTracker`  
Project ref: `rskhuqxfpbxofgfdheql`  
Region: Singapore (`ap-southeast-1`)

The V2 database migration is in `supabase/migrations/`. It creates:
- `store_backups`: one private JSON backup per signed-in owner, protected by RLS.
- `customer_share_links`: token hashes only; anonymous clients cannot query it.
- `store_subscriptions`: server-managed subscription state; users can only read their own status.

The `customer-share` Edge Function creates high-entropy links for authenticated owners and serves a limited read-only customer DTO for valid tokens. The raw token is never stored in the database.

## Google OAuth setup (required)

1. In Google Cloud Console, create an OAuth 2.0 Client ID of type **Web application**.
2. In Supabase Dashboard > Authentication > Sign In / Providers > Google, enable Google and paste the Google Client ID and Client Secret.
3. In Supabase Dashboard > Authentication > URL Configuration, set the Site URL to the deployed web app URL.
4. Add the deployed web app URL and `capacitor://localhost` to the allowed redirect URLs. If your Capacitor Android build uses a different origin, add that exact origin too.
5. The app uses Supabase Google OAuth with the current app origin as its redirect target.

Google OAuth is intentionally not considered configured until the provider credentials are added in the Supabase Dashboard.

## Android app updates

- Web/package version: `2.0.0`.
- Android application ID remains `ph.utangtracker.app`.
- GitHub Actions sets a monotonically increasing Android `versionCode` using the workflow run number.
- For seamless in-place APK updates, sign every release with the **same persistent Android signing key**. Debug builds from different CI runners may have different debug certificates and therefore may not install over one another. Do not uninstall a production install to work around a signing mismatch.

## Subscription flags

The ₱99/month plan is a display/configuration placeholder only. Payment collection, premium activation, and renewal are disabled pending explicit owner approval and payment provider setup. Never trust a client-side premium flag; update subscription state through a verified server-side payment workflow.

## Offline and cloud behavior

All records continue to save locally first. When a signed-in user is online, the app syncs the complete store snapshot to their own RLS-protected row. A manual cloud backup is available from More. Offline changes remain on-device until connectivity returns and sync succeeds.

## Development

```bash
npm install
npm run dev
npm run build
```
