# ChipIn

ChipIn is a Flutter web app for splitting group expenses offline.

## Build and run

Use Flutter 3.44 or newer and Node.js 22 or newer.

```sh
node tool/build_pwa.mjs
python -m http.server 8080 --bind 127.0.0.1 --directory build/web
```

Open `http://127.0.0.1:8080`. The production files are in `build/web`. Serve them over HTTPS for installation outside localhost. To serve from a subdirectory, pass its path at build time, for example `node tool/build_pwa.mjs --base-href /chipin/`.

The first build downloads Flutter's matching font files. The release serves those fonts and CanvasKit from the same origin. Visit the app once while online so its service worker can cache the release for offline launches. Groups and entries are stored in the current browser profile and origin.

## Verify

```sh
flutter analyze
flutter test
node tool/verify_offline.mjs /path/to/chromium
```

The Chromium check shuts down the release server, creates a group, adds an expense, records a payment, saves a cropped photo, then reopens the app and checks the saved data. Set `CHIPIN_SCREENSHOTS_DIR` to retain the browser captures at the Android reference viewport size.

The offline currency catalog uses the displayed exchange rates captured from Android. Rates with limited displayed precision can yield different conversions. Online group sharing, invitations, rate refreshes, and purchases are deferred. The browser handles photo and contact picking, file downloads, and installation.
