Drift Web runtime assets
========================

Both assets are from the installed Drift 2.35.4 release:

- https://github.com/simolus3/drift/releases/download/drift-2.35.4/sqlite3.wasm
- https://github.com/simolus3/drift/releases/download/drift-2.35.4/drift_worker.js
  (saved as drift_worker.dart.js).

Keep these files together when updating Drift / sqlite3. Flutter copies them
to the Web output next to index.html. Serve sqlite3.wasm as application/wasm
and the worker as JavaScript, without rewriting either request to index.html.
Use HTTPS or localhost for browser storage APIs. Drift selects persistent
OPFS or IndexedDB storage and keeps existing databases on their storage API;
FORGE rejects Drift's in-memory fallback. Keep the same origin to retain data.
