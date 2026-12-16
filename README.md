# UtangTracker

Mobile-first sari-sari store utang tracker. Built with React, TypeScript, Vite and Capacitor. Data stays on this device using browser local storage; export backups regularly.

## Run locally

```bash
npm install
npm run dev
```

## Build Android APK

```bash
npm install
npm run build
npx cap add android
npx cap sync android
cd android && ./gradlew assembleDebug
```

The debug APK is at `android/app/build/outputs/apk/debug/app-debug.apk`. GitHub Actions builds this APK on pushes to main and manual workflow dispatch; download it from Actions → Build Android APK → Artifacts.

## Notes
- V1 is single-owner and local-device only; no customer accounts or cloud sync.
- Export a JSON backup regularly. CSV exports are available for customers, utang and payments.
- Clearing browser/app data or uninstalling can erase local records. Keep backups outside the device.
