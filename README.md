# UtangTracker V2

Mobile-first sari-sari store utang tracker built with React, TypeScript, Vite and Capacitor. The app is local-first and supports offline use; optional Supabase sign-in enables private cloud backup and sync.

## Deploy to Vercel

This repository is configured for Vercel.

1. Open https://vercel.com/new and import `veyl-dev/UtangTracker`.
2. Keep the detected Vite settings, or use:
   - Framework Preset: **Vite**
   - Install Command: `npm install`
   - Build Command: `npm run build`
   - Output Directory: `dist`
3. Click **Deploy**.

No server-side environment variables are required for the current client because the Supabase project URL and publishable key are configured in the app. The publishable key is intended for browser use; access to customer data is enforced by database RLS and the Edge Function.

Customer share links use the deployed Vercel origin, for example `https://your-domain.vercel.app/?share=TOKEN`. Use the Vercel production URL as the Supabase Auth Site URL and add it to the allowed redirect URLs.

## Supabase project

Project: `UtangTracker`  
Project ref: `rskhuqxfpbxofgfdheql`  
Region: Singapore (`ap-southeast-1`)

The V2 database migration is in `supabase/migrations/`. It creates:
- `store_backups`: one private JSON backup per signed-in owner, protected by RLS.
- `customer_share_links`: token hashes only; anonymous clients cannot query it.
- `store_subscriptions`: server-managed subscription state; users can only read their own status.

The `customer-share` Edge Function creates high-entropy links for authenticated owners and serves a limited read-only customer DTO for valid tokens. The raw token is never stored in the database.

## Google OAuth setup (required for cloud sign-in)

1. In Google Cloud Console, create an OAuth 2.0 Client ID of type **Web application**.
2. In Supabase Dashboard > Authentication > Sign In / Providers > Google, enable Google and paste the Google Client ID and Client Secret.
3. In Supabase Dashboard > Authentication > URL Configuration, set the Site URL to your Vercel production URL.
4. Add the Vercel production URL, any preview URL you will use, and `capacitor://localhost` to the allowed redirect URLs. If your Capacitor Android build uses a different origin, add that exact origin too.
5. The app uses Supabase Google OAuth with the current app origin as its redirect target.

Google OAuth is not configured until the provider credentials are added in the Supabase Dashboard.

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

For Android, run `npx cap sync android` and build through the GitHub Actions workflow.
