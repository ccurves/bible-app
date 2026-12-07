# Bible App

An offline-first Bible reader built with Flutter. It ships with the complete
**King James Version** (public domain, 66 books / 31,102 verses) bundled as an
asset and imported into an on-device SQLite database on first launch — so
reading and search work with no network connection.

## Features

- **Reader** — browse any book and chapter with clean, readable typography and
  previous/next chapter navigation.
- **Full-text search** — fast search across the whole Bible, powered by SQLite
  FTS5 (Porter stemming), with tap-to-open results.
- **Bookmarks** — save verses and jump back to them; swipe to delete.
- **Highlights** — mark verses in one of several colors; persisted locally.
- **Light & dark themes** that follow the system setting.

## Architecture

- **Flutter** + **Riverpod** for state management, **go_router** for navigation.
- **sqflite** for local storage. On first run, `BibleImporter` reads
  `assets/bibles/manifest.json`, loads each listed translation, and seeds the
  `verses` table plus an FTS5 mirror (`verses_fts`) for search.
- UI is split by feature under `lib/src/features/` (home, reader, search,
  bookmarks, highlights); data access lives in `lib/src/data/`.

## Adding another translation

1. Add a JSON file under `assets/bibles/` in the format shown by
   `assets/bibles/kjv.json`:

   ```jsonc
   {
     "id": "WEB",
     "abbrev": "WEB",
     "name": "World English Bible",
     "language": "en",
     "license": "Public Domain",
     "books": [
       {
         "code": "GEN", "name": "Genesis", "order": 1, "testament": "OT",
         "chapters": [
           { "number": 1, "verses": [ { "number": 1, "text": "In the beginning..." } ] }
         ]
       }
     ]
   }
   ```

2. List it in `assets/bibles/manifest.json`:

   ```json
   [
     { "id": "KJV", "file": "kjv.json" },
     { "id": "WEB", "file": "web.json" }
   ]
   ```

Book codes follow the OSIS convention (e.g. `GEN`, `PSA`, `JHN`).

## Running

```sh
flutter pub get
flutter run
```

The Android debug APK is also built in CI (see `.github/workflows/android.yml`).
