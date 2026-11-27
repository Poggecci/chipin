# ChipIn

ChipIn is a Flutter web app for splitting group expenses offline.

## Build and run

Use Flutter 3.50.1 or newer and Node.js 22 or newer.

```sh
node tool/build_pwa.mjs
node tool/serve_pwa.mjs
```

Open `http://127.0.0.1:8080`. The production files are in `build/web`. Serve them over HTTPS for installation outside localhost. To serve from a subdirectory, pass its path at build time, for example `node tool/build_pwa.mjs --base-href /chipin/`.

The default release uses Skwasm with deferred reports and falls back to JavaScript and CanvasKit on browsers that cannot run it. The first build downloads Flutter's matching font files. The release serves these fonts and its renderers from the same origin. The local preview serves Brotli to compatible browsers and accepts an optional port. After the first Flutter frame, the service worker starts caching the release for offline launches.

The HTML loading bar appears before Flutter starts and is removed on the first Flutter frame. Build with `--variant canvaskit` to use JavaScript and CanvasKit or `--variant webparagraph` to try WebParagraph with browser fallback. Add `--html-first` to load Flutter after the user opens the app. These commands start a separate CanvasKit preview.

```sh
node tool/build_pwa.mjs --variant canvaskit --output build/canvas
node tool/serve_pwa.mjs 8081 build/canvas
```

## Group history

Open **Group history** from the group menu and choose **Payments** to see payment changes. **Restore before** returns the group to the state before the selected action, including its balances. Each restore is itself recorded, so you can also restore the state that preceded it. Archive a group to hide it from the active list. Its history is accessible from **Archived groups**.

Groups are stored as binary Protobuf records in an append-only IndexedDB journal in the current browser profile and origin. Each action records changed fields, and suggested payments saved together form one action.

## Transfer a group

Choose **Export group** in the group menu. **Download group file** saves a `.chipin.txt` file, and **Share group file** opens the system share sheet when the browser supports file sharing. Otherwise it downloads the file. Archived groups can be exported from their history screen.

On another device, open ChipIn and choose **Import group** from the welcome screen or the group drawer's add menu. Select the file to bring over the ledger, photo, and history. Importing a file with a group ID already on the device creates a separate copy. Changes made after export stay on the device where they were made.

The transfer file wraps binary Protobuf in text so native share sheets can handle it as a standard attachment. The journal and transfer schema use Protobuf Edition 2024. Generate the Dart bindings with `protoc` 32 or newer and `protoc_plugin` 25.1.0 on your PATH.

```sh
protoc -Iproto --dart_out=lib/src/proto proto/ledger.proto
```

## Verify

```sh
flutter analyze
flutter test
node tool/verify_offline.mjs /path/to/chromium
```

The Chromium check takes the app offline, creates a group, adds an expense, records a payment, exports a PDF summary, saves a cropped photo, then reopens the app, rolls back the payment, and transfers the group through a simulated system share sheet. Set `CHIPIN_SCREENSHOTS_DIR` to retain browser captures or `CHIPIN_VERIFY_URL` to run the same check against a deployed HTTPS URL. To test a separate build, set `CHIPIN_VERIFY_RELEASE` to its directory. A Wasm build's CanvasKit fallback can be tested with `CHIPIN_VERIFY_FORCE_JS=1`. To exercise WebParagraph in Chromium when its text API is disabled by default, set `CHIPIN_VERIFY_TEXT_CLUSTER=1` and `CHIPIN_VERIFY_RENDERER=webparagraph`.

The offline currency catalog uses the displayed exchange rates captured from Android. Rates with limited displayed precision can yield different conversions. Live group sync, rate refreshes, and purchases are deferred. The browser handles photo and contact picking, file downloads, and installation.

## Deploy to GitHub Pages

Set **Settings → Pages → Source** to **GitHub Actions**. The [Pages workflow](.github/workflows/pages.yml) builds and deploys the PWA on every push to `main`. It uses the Pages base path so the app and its offline cache work when hosted in a subdirectory.

## License

ChipIn is available under the [MIT License](LICENSE.md). Third-party assets retain their own licenses.
