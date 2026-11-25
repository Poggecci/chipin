# ChipIn

ChipIn is a Flutter web app for splitting group expenses offline.

## Build and run

Use Flutter 3.44 or newer and Node.js 22 or newer.

```sh
node tool/build_pwa.mjs
python -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Open `http://127.0.0.1:8080`. The production files are in `build/web`. Serve them over HTTPS for installation outside localhost. To serve from a subdirectory, pass its path at build time, for example `node tool/build_pwa.mjs --base-href /chipin/`.

The first build downloads Flutter's matching font files. The release serves those fonts and CanvasKit from the same origin. Visit the app once while online so its service worker can cache the release for offline launches.

## Group history

Open **Group history** from the group menu and choose **Payments** to see payment changes. **Restore before** returns the group to the state before the selected action, including its balances. Each restore is itself recorded, so you can also restore the state that preceded it. Archive a group to hide it from the active list. Its history is accessible from **Archived groups**.

Groups are stored in an append-only IndexedDB journal in the current browser profile and origin. Each action writes one record containing the changed fields, and suggested payments saved together form one action. On the first launch after upgrading, existing groups and custom categories from the same origin are imported as a baseline. Existing balances are preserved and history begins at that baseline.

## Verify

```sh
flutter analyze
flutter test
node tool/verify_offline.mjs /path/to/chromium
```

The Chromium check takes the app offline, creates a group, adds an expense, records a payment, saves a cropped photo, then reopens the app and rolls back the payment. Set `CHIPIN_SCREENSHOTS_DIR` to retain browser captures or `CHIPIN_VERIFY_URL` to run the same check against the deployed HTTPS URL.

The offline currency catalog uses the displayed exchange rates captured from Android. Rates with limited displayed precision can yield different conversions. Online group sharing, invitations, rate refreshes, and purchases are deferred. The browser handles photo and contact picking, file downloads, and installation.

## Deploy to Netlify

Build and verify the release before uploading it. This repository uses a manual deploy of `build/web`. Run the deploy command from a directory linked to the ChipIn project. [Netlify CLI manual deploys](https://docs.netlify.com/deploy/create-deploys/)

```sh
node tool/build_pwa.mjs
netlify deploy --prod --no-build
```
