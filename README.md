# Week 7 — Offline-First Upgrade (Drift & Hive + Sync Engine + NetworkService)

Week 6 app upgraded to a full **Offline-First** architecture with **dual local
storage** (Drift/SQLite & Hive/NoSQL), a two-phase **sync engine** and
**network monitoring** with a global offline banner.

## Highlights

1. **Dual local storage** — `CategoryLocalSource` interface implemented by
   `CategoryDriftLocalSource` (Drift/SQLite via `AppDatabase`) and
   `CategoryHiveLocalSource` (Hive/NoSQL). Switch engines with one flag:
   ```dart
   const bool useHiveStorage = false; // in main.dart
   ```
2. **Sync engine** — every add/edit/delete is saved locally first with a
   `SyncStatus` (`synced`, `pendingCreate`, `pendingUpdate`, `pendingDelete`).
   `sync()` runs two phases: **Push Pending** then **Pull & Merge**.
   4xx responses trigger a **rollback**; network errors keep records pending.
3. **Network monitoring** — `NetworkService` merges `connectivity_plus` with a
   real HTTP HEAD check to the server. `GlobalConnectionBanner` is shown via
   `GetMaterialApp.builder`. Auto-sync runs through
   `ever(_network.isOnline, ...)` when connectivity returns.
4. **Sync UI** — status badges (green = synced, yellow = pending,
   blue = syncing), a statistics bar (synced/pending counts + sync button)
   and a **dual delete dialog** (phone only vs. delete permanently).

## Structure (new / changed parts)

```
lib/
├── main.dart                              # useHiveStorage toggle + engine init
├── core/
│   ├── sync/sync_status.dart              # synced / pendingCreate / pendingUpdate / pendingDelete
│   └── services/network_service.dart      # connectivity_plus + HTTP HEAD check
├── data/
│   └── local/
│       ├── category_local_source.dart     # abstract interface
│       ├── drift/
│       │   ├── app_database.dart          # Drift AppDatabase + Categories table
│       │   └── category_drift_local_source.dart
│       └── hive/
│           └── category_hive_local_source.dart
├── domain/
│   ├── entities/category_entity.dart      # + serverId, syncedName, syncStatus
│   ├── repositories/category_repository.dart  # + sync() / deleteLocalOnly()
│   └── usecases/                          # + SyncCategories / DeleteLocalCategory
├── data/repositories/category_repository_impl.dart  # offline-first engine
└── features/
    ├── widgets/global_connection_banner.dart
    └── categories/
        ├── controllers/category_controller.dart   # ever() auto-sync + stats
        ├── views/categories_page.dart             # stats bar + dual delete
        └── widgets/category_card.dart             # sync badges
```

## How to run

```bash
flutter create --project-name week7_app .   # platform folders (once)
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generates Drift code
flutter run
```

> ⚠️ The API is plain **HTTP** — on Android add
> `android:usesCleartextTraffic="true"` to `AndroidManifest.xml`
> (or point `baseUrl` in `api_constants.dart` to an HTTPS API).

## Try it

1. Login, add a category while **online** → badge turns green (synced).
2. Turn on **airplane mode**, add/edit/delete → badges turn yellow (pending).
3. Turn airplane mode **off** → auto-sync fires, badges turn green.
4. Tap the trash icon → choose *Phone only* (server copy stays) or
   *Delete permanently* (also deleted on the server).

## Tests

```bash
flutter test
```
