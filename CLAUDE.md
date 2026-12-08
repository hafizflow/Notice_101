# CLAUDE.md — Notice 101 (10 Minute School Flutter assessment)

You are pairing with me as a senior Flutter engineer. The full brief is in `docs/Assessment_Brief.pdf`.
Read it before any non-trivial change. When this file and the brief disagree, the brief wins. Tell me about the conflict.

## Product in one line

One screen of notices for students. Unread notices stand out. Tapping a notice expands it in place and marks it read straight away (optimistic). If the save fails, the change rolls back kindly with a snackbar that offers Retry.

## Stack (non-negotiable)

- Latest stable Flutter and Dart 3. Check `flutter --version`. Add packages with `flutter pub add` so you get the current versions, and follow the current API of the version that resolves (e.g. Riverpod 3, Freezed 3). Don't write code from memory of older majors.
- flutter_riverpod + riverpod_annotation (codegen, `@riverpod`), riverpod_generator, riverpod_lint/custom_lint
- go_router, dio, freezed + json_serializable, easy_localization, shared_preferences, connectivity_plus
- build_runner for codegen. Commit the generated `*.g.dart` / `*.freezed.dart` files so the repo runs right after cloning.

## Architecture

```
lib/
  main.dart          # bootstrap: bindings, easy_localization, prefs, ProviderScope
  app.dart           # MaterialApp.router, themes, locale
  core/
    config/          # AppConfig (mock delay, flags)
    debug/           # DebugSwitches (fail next load/save once, force empty) + debug sheet (kDebugMode only)
    network/         # Dio provider, ConnectivityInterceptor, MockApiAdapter (HttpClientAdapter)
    storage/         # ReadStateStore (shared_preferences)
    error/           # AppException -> Failure mapping
    l10n/            # locale helpers, relative time, Bangla digits
    router/          # go_router config
    theme/           # AppTheme light/dark, AppSpacing + AppColors ThemeExtensions
    widgets/         # shared: Skeleton, StateView (empty/error)
  features/notices/
    domain/          # Notice entity, NoticeCategory, LocalizedText, NoticeRepository (abstract), failures
    data/            # NoticeDto, NoticeRemoteDataSource, NoticeRepositoryImpl, providers
    presentation/    # controllers (Notifiers), filter state, screen, widgets
assets/mock/notices.json
assets/translations/{en,bn}.json
```

Layer rules:

- `presentation` imports only `domain`, plus `core`. Never `data`. The repository provider is declared in `domain` or wired through a provider whose type is the abstract `NoticeRepository`.
- `domain` is pure Dart. No Flutter, no Dio, no JSON.
- DTO ↔ entity mapping lives in `data`.
- Errors cross layer borders as typed failures (a sealed class). The UI never shows `e.toString()` or a raw DioException.

## Mock API contract (implemented as a Dio HttpClientAdapter, in-memory state)

| Call | Returns |
|---|---|
| GET /notices | 200 `{ server_time, notices: [...] }` |
| GET /notices?filter=unread | same shape, only `is_read: false` |
| POST /notices/{id}/read | 200 `{ id, is_read: true }` |
| POST /notices/read-all | 200 `{ updated: <count> }` |

- The seed comes from `assets/mock/notices.json`: 12 fictional notices, EN + BN, categories `classes|exams|general|payments`.
- Delay: 5 s for GET (per the States section, so skeletons are visible). Shorter for POST. Both come from `AppConfig`.
- Read flags live in memory inside the mock. After a successful POST, the next GET reflects it.
- No random errors. `DebugSwitches.failNextLoad` / `failNextSave` fail exactly once and then reset. `forceEmpty` returns `notices: []`.
- `ConnectivityInterceptor` rejects requests with a connection error when the device is offline. That makes "turn off internet" show the Error state even though the API is mocked.
- `published_at` may be `HH:mm:ss` (a time on the `server_time` date) or full ISO-8601. Parse both, and document it.

## Read state persistence

- On a successful save, write the id(s) to `ReadStateStore`.
- When fetching, the repository merges: `isRead = server.isRead || localReadIds.contains(id)`. The state survives an app restart even though the mock's memory resets.

## State management rules

- `NoticesController` (`@riverpod` AsyncNotifier) owns the list. Filters (`All/Unread`, category) live in a separate notifier. `visibleNotices` and `unreadCount` are derived providers.
- Optimistic markRead: update state first, then call the repo. On failure, revert ONLY that item and return a typed outcome so the UI shows the snackbar with Retry.
- Double-tap guard: keep a `Set<String>` of in-flight ids. Mark all read has its own in-flight flag.
- Mark all read: take a snapshot of the previous read flags, flip everything, roll back to the snapshot on failure.
- A refresh that finishes while saves are in flight must keep pending optimistic reads (overlay them).
- Pull-to-refresh keeps the current data on screen. A refresh error then shows a snackbar, not the full error view.

## UI/UX rules

- Unread must be clear without colour: bold title, a "New" text pill, a leading dot, and a Semantics label. Read items fade (lower opacity/weight).
- The card expands in place (AnimatedSize). There is NO detail route.
- States: skeleton list (loading), empty ("No notices yet"), Unread filter empty ("You're all caught up"), error with Retry.
- Unread count badge updates the moment state changes.
- Every colour and spacing value comes from the theme (`ColorScheme`, `AppSpacing`, `AppColors` extensions). No `Color(0x..)` or magic numbers in widgets.
- Palette seed: primary #0891B2, surface tint #E6F6FA, ink #0F2530, error #E5484D. Light + dark.
- Every user-facing string goes through easy_localization keys (`'notices.title'.tr()`). EN and BN must have identical key sets. A language toggle is in the app bar.
- Minimum tap target 48dp. Text scales without overflow up to 1.3×.

## Code quality

- `flutter analyze` with zero issues, and `dart format .` clean, before every commit.
- Small widgets, const constructors, no business logic in `build`.
- Tests: repository (merge, mapping, failure mapping), controller (optimistic, rollback, double tap, mark-all rollback), widget tests for loading/empty/error. Use ProviderContainer overrides and fakes. No network.
- Conventional commits (`feat:`, `fix:`, `test:`, `docs:`, `chore:`). One logical change per commit.

## Working agreement

- Before each phase: give a short plan, then implement, then run analyze + format + tests, then show a summary of the files changed and why.
- Ask me before adding a package not listed above.
- After every prompt I give you, append it verbatim to `docs/AI_PROMPTS.md` (numbered, with date), plus a one-line note on what you produced. This is a required deliverable.
- Explain any non-obvious decision in a short code comment or in README "Key decisions". I must be able to defend every file in an interview.
