# Notice 101

A single-screen notice board for students, built for the 10 Minute School Flutter assessment
([brief](docs/Assessment_Brief.pdf), [plan and decisions](docs/PLAN.md)).

> Unread notices stand out. Tapping one opens it in place and marks it read straight away. If the
> save fails, the change rolls back kindly: the notice turns unread again and a snackbar offers
> **Retry**. English and Bangla, light and dark.

<p align="center">
  <img src="docs/screenshots/notice_opened.png" width="200" alt="Notice opened"/>
  <img src="docs/screenshots/loading.png" width="200" alt="Loading skeleton"/>
  <img src="docs/screenshots/caught_up.png" width="200" alt="All caught up"/>
  <img src="docs/screenshots/dark.png" width="200" alt="Dark mode"/>
</p>

## At a glance

| | |
|---|---|
| **Platform** | Flutter 3.50.2 stable, Dart 3.14.2 |
| **State** | flutter_riverpod 3 + riverpod_annotation (`@riverpod` codegen) |
| **Navigation** | go_router (one route; there is no detail screen) |
| **Data** | Dio with a mock `HttpClientAdapter`, `assets/mock/notices.json` (12 notices, EN + BN) |
| **Models** | freezed + json_serializable (generated files are committed) |
| **Persistence** | shared_preferences (read state survives a restart) |
| **i18n** | easy_localization, English + Bangla, identical key sets (tested) |
| **Quality** | `flutter analyze` clean, formatted, **114 tests**, CI on every push |

## Contents

- [30-second demo path](#30-second-demo-path)
- [How to run](#how-to-run)
- [How to trigger each state](#how-to-trigger-each-state)
- [Brief coverage](#brief-coverage)
- [Architecture](#architecture)
- [Mock API contract](#mock-api-contract)
- [Key decisions](#key-decisions)
- [Testing](#testing)
- [What I cut](#what-i-cut)
- [What I'd do with more time](#what-id-do-with-more-time)
- [AI usage](#ai-usage)
- [Screenshots](#screenshots)

## 30-second demo path

1. Launch: the skeleton shows for 5 s, then 12 notices with a **6 unread** badge.
2. Tap an unread card: it expands in place and the badge drops to 5 at once.
3. Debug sheet (bug icon) → *Fail next save* → tap another unread card: it rolls back and a snackbar offers **RETRY**.
4. Tap **Unread**, then **Mark all read**: "You're all caught up".
5. Switch to **বাং**, then dark mode. Switch airplane mode on and relaunch to see the Error state.

## How to run

Requirements: Flutter **3.50.2** stable (Dart 3.14.2) or newer, an Android emulator/device or the
iOS simulator. The project uses the `material_ui` package, so older Flutter versions will not
resolve the SDK constraint (`^3.14.2`).

```bash
flutter --version          # 3.50.2 • channel stable
flutter pub get
flutter run                # debug build: includes the debug sheet
```

Generated code (`*.g.dart`, `*.freezed.dart`) is committed, so the app runs straight after
cloning. After changing an annotated file, regenerate:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Checks (the same ones CI runs, see `.github/workflows/ci.yaml`):

```bash
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

## How to trigger each state

In a **debug** build, the bug icon in the app bar opens the debug sheet. It does not exist in
release builds.

| State | How |
|---|---|
| **Loading** (skeleton) | Launch the app, or Retry from the error view. Every load waits **5 s** (`AppConfig.getDelay`). Retry always shows the skeleton for at least 0.8 s (`AppConfig.minRetryLoading`), even if the request fails at once because you are offline. |
| **Notices** | Wait for the load. 12 notices, 6 unread. |
| **Notice opened** | Tap a card. It expands in place and the badge counts down at once. Tap again to close. |
| **Save failed (rollback)** | Debug sheet → *Fail next save* → tap an unread notice. It goes back to unread and closed, and a snackbar says *Couldn't mark as read* with **RETRY**. The switch resets after one failure. |
| **Error** | Turn on airplane mode (Wi-Fi and data off) and relaunch the app. Reconnect, then tap Retry. Without touching the network: debug sheet → *Force empty* → pull to refresh → turn *Force empty* off and *Fail next load* on → pull to refresh again. (With notices on screen a failed refresh is only a snackbar, by design.) |
| **Empty** | Debug sheet → *Force empty* → pull to refresh. (Replaces the brief's "comment out the mock response", so no code edit is needed.) |
| **Caught up** | Tap *Mark all read*, then the *Unread* chip. Or tap *Unread* after reading everything. |
| **Dark mode** | System dark mode, or debug sheet → Theme → Dark. |
| **Bangla** | The **বাং** button in the app bar (it shows **EN** while in Bangla). The choice is remembered. |
| **Swipe / Undo** | Swipe a card left or right to toggle read/unread; the snackbar offers **UNDO**. |
| **Attachment chip** | Open *Exam routine published* or *Fee reminder*. |

Pull to refresh with notices on screen keeps the list, and a failed refresh shows a snackbar
instead of the error view. With an empty list there is nothing to keep, so a failed refresh shows
the error view.

## Brief coverage

| Brief requirement | Where it lives |
|---|---|
| Repository over a mock API, 5 s delay | `NoticeRepositoryImpl` over a Dio `MockApiAdapter` |
| All / Unread chips, unread badge, pull to refresh | `NoticesScreen`, `unreadCountProvider`, `noticeFilterProvider` |
| Optimistic mark read and Mark all read, with rollback | `NoticesController` returns a sealed `SaveOutcome` |
| Double-tap protection | in-flight id `Set` plus a mark-all flag |
| Expand in place, no detail route | `AnimatedSize` card, one route |
| Read state survives a restart | `ReadStateStore` merged in the repository |
| Loading, Empty, Error states | skeleton, "No notices yet", error view with Retry |
| Unread clear without colour | bold title, "New" pill with dot, semantics label |
| EN + BN, no hard-coded text | easy_localization; key parity test |
| Colours and spacing from the theme, light + dark | `AppColors` / `AppSpacing` extensions; architecture test |
| Screens never import data | `test/architecture_test.dart` |
| Bonus: category chips, swipe with undo, attachment chip | all three done |
| 3+ commits, analyze clean, formatted | 21 commits; CI runs analyze, format, test |
| README, AI log, screenshots, recording | this file, `docs/AI_PROMPTS.md`, [Screenshots](#screenshots) |

## Architecture

```
lib/
  main.dart     composition root: SharedPreferences, ProviderScope overrides, EasyLocalization
  app.dart      MaterialApp.router: themes, theme mode, locale + localization delegates
  core/         feature-agnostic building blocks
    config/     AppConfig (delays), Clock, noRetry
    debug/      DebugSwitches (one-shot failures, force empty) + kDebugMode sheet
    network/    MockApiAdapter (Dio HttpClientAdapter), ConnectivityInterceptor, Dio provider
    storage/    SharedPreferences provider, ReadStateStore
    error/      AppException (the only code that understands DioException)
    l10n/       locales, relative time, Bangla digits
    router/     go_router (one route)
    theme/      Palette, AppTheme, AppColors + AppSpacing ThemeExtensions, theme mode
    widgets/    Shimmer/SkeletonBox, StateView, LanguageToggleButton
  features/notices/
    domain/        Notice, LocalizedText, NoticeCategory, NoticeFailure, NoticeRepository  (pure Dart)
    data/          NoticeDto, published_at parser, mapper, remote data source, repository impl
    presentation/  controllers (Riverpod notifiers), NoticeActions, screen, widgets
```

Dependency direction:

```
presentation ──▶ domain ◀── data ──▶ core/network, core/storage, core/error
      │                                   ▲
      └────────────▶ core (theme, l10n, widgets, debug)

main.dart wires data into domain:
  noticeRepositoryProvider (domain, abstract)  ◀─override─  noticeRepositoryImplProvider (data)
```

Provider graph (A → B means A watches/reads B):

```
NoticesScreen ─▶ noticesControllerProvider ─▶ noticeRepositoryProvider (abstract)
              ─▶ visibleNoticesProvider ─▶ noticesController, noticeFilterProvider
              ─▶ unreadCountProvider ─▶ noticesController
              ─▶ presentCategoriesProvider ─▶ noticesController
              ─▶ expandedNoticeIdProvider, markAllInFlightProvider, clockProvider

noticeRepositoryImplProvider ─▶ noticeRemoteDataSourceProvider ─▶ dioProvider
                             ─▶ readStateStoreProvider ─▶ sharedPreferencesProvider
dioProvider ─▶ mockApiAdapterProvider ─▶ appConfigProvider, clockProvider, debugSwitchesProvider
            ─▶ isOnlineProvider (connectivity_plus)
```

Layer rules are enforced by `test/architecture_test.dart`: presentation never imports `data/`,
domain imports no Flutter/Dio/JSON, and only `palette.dart` contains colour literals.

## Mock API contract

| Call | Returns |
|---|---|
| `GET /notices` | 200 `{ server_time, notices: [...] }` |
| `GET /notices?filter=unread` | same shape, only `is_read: false` |
| `POST /notices/{id}/read` | 200 `{ id, is_read: true }` (404 for an unknown id) |
| `POST /notices/read-all` | 200 `{ updated: <count> }` |
| `POST /notices/{id}/unread` | 200 `{ id, is_read: false }`: **contract extension**, see below |

- Implemented as a Dio `HttpClientAdapter`, so requests go through the real Dio stack
  (interceptors, status codes, JSON). Pointing at a real server means removing one line.
- The app filters Unread on the client, so it never calls `GET /notices?filter=unread`; the mock,
  data source and repository still support it (covered by tests).
- Seed: `assets/mock/notices.json`, 12 fictional notices in English and Bangla. The brief's 5 are
  kept verbatim (with the PDF's broken Bangla characters fixed) plus 7 more.
- Read flags live in memory in the mock; the next GET reflects a successful POST.
- No random errors. *Fail next load* / *Fail next save* fail exactly one request (503 / 500) and
  reset. *Force empty* returns `notices: []` until turned off.

**Extension: `POST /notices/{id}/unread`.** The bonus asks for swipe to mark read *or unread*,
but the brief's API has no way to mark a notice unread. Rather than fake it on the client, the
mock gains a symmetric endpoint, and marking unread follows the same optimistic + rollback +
double-tap rules as marking read. A real backend would need the same endpoint.

**`published_at`.** The brief's sample sends only a time (`"09:45:00"`). It is read as that time
on the `server_time` date; if that would be after `server_time` it is taken as the previous day
(a notice can't be from the future). Full ISO-8601 is accepted too. Unparseable values fall back
to `server_time` instead of failing the whole list. The 7 added notices use ISO-8601, and the mock
shifts their dates by whole days so the demo always shows "Yesterday", weekdays, etc.

## Key decisions

Each links to the longer reasoning in [docs/PLAN.md](docs/PLAN.md) section 2 where there is one.

**State and data flow**
- **Optimistic, with a typed outcome.** `markRead` / `markUnread` / `markAllRead` change state
  first, then call the repository, and return a sealed `SaveOutcome`
  (`SaveSucceeded` / `SaveRolledBack(failure)` / `SaveIgnored`). The controller never knows about
  snackbars; `NoticeActions` decides the feedback. *Trade-off:* a little more ceremony than
  catching exceptions in the widget, but the rollback rules are unit-tested without widgets.
- **Rollback reverts only what failed.** A single failed save flips only that notice back. A failed
  mark-all restores a snapshot of exactly the flags it changed. A single save that fails *after*
  a mark-all succeeded is not rolled back (the server already has it read).
- **Double-tap guard:** a `Set<String>` of in-flight ids plus a mark-all flag; repeats return
  `SaveIgnored` and send nothing. *Mark all read* is disabled while saving.
- **Refresh never undoes a pending save.** Pending optimistic flags are overlaid onto the fresh
  list, and a response from an older fetch is dropped (generation counter).
- **Pull to refresh keeps the list.** A failed refresh with data on screen is a snackbar; the full
  error view is only for "nothing to show".
- **Riverpod 3 auto-retry is off** for the notices controller (`retry: noRetry`). Otherwise a
  failed load silently retries and the Error state the brief asks for never shows.
- **Rollback = the tap never happened** (A8): unread *and* closed, matching the "Save failed"
  wireframe. RETRY re-sends the save.
- **Unread filter keeps what you just opened** (A10) until the filter changes or you refresh, so a
  card doesn't vanish while you read it. Mark all read in that view goes straight to "You're all
  caught up".
- **One card open at a time** (A14). It keeps the list scannable and matches the wireframe; a
  `Set<String>` would allow several.
- **Unread badge counts every category** (A13).

**Persistence**
- **`ReadStateStore` keeps overrides `{id: isRead}`, not a set of read ids** (A7). This differs
  from CLAUDE.md's `server || localReadIds` rule: with swipe-to-unread, a notice the seed calls
  read can be marked unread, and a read-ids set could not remember that across a restart. Merge
  rule: `isRead = override[id] ?? server.isRead`. Without the swipe bonus it behaves exactly like
  the original rule.
- **Persist only after the server says yes**, so a failed save leaves nothing a restart could
  resurrect.

**Mock and errors**
- **5 s GET, 0.6 s POST** (A2). The brief says 5 s in the States section and "about half a second"
  in the Mock API section; the States requirement is explicit and testable, so loads take 5 s.
  Saves are short so the optimistic update is what you notice. Both live in `AppConfig`.
- **"Turn off the internet" works with a mocked API** (A3): `ConnectivityInterceptor` rejects
  requests with a connection error when the device is offline. connectivity_plus only reports
  whether a network interface is up, and it wrongly said `none` on the iOS simulator while the Mac
  was online (every load then failed). So a `none` is double-checked with a 3 s DNS lookup before
  the device counts as offline; airplane mode still fails the lookup.
- **Retry always looks alive.** Offline, a request fails in milliseconds and the skeleton would
  flash by unseen. `retry()` holds the skeleton for at least `minRetryLoading` (0.8 s); the time
  overlaps a slow load instead of adding to it. The screen also checks "loading" before "error",
  because Riverpod keeps the previous error on the state while a retry runs.
- **Errors cross layers as types.** `AppException.fromDio` is the only place that knows Dio;
  the repository maps it to the sealed `NoticeFailure` (network / server / unknown), and the UI
  shows only translated strings. Malformed JSON becomes `UnknownFailure`.
- **The repository provider lives in domain, typed as the abstract interface**, and `main.dart`
  overrides it with the data implementation. Presentation can then depend on it without importing
  data. riverpod_annotation is pure Dart, so domain stays Flutter-free.

**UI**
- **Unread without colour** (R11): bold title, a "• New" pill (dot + word), and a screen-reader
  label starting "Unread notice". Read notices fade by colour and weight, and only the decorative
  icon tile uses opacity, so faded text still meets 4.5:1 contrast.
- **Contrast**: white on the brand cyan `#0891B2` is 3.7:1, below WCAG AA for normal text, so in
  light mode text-bearing fills (selected chip, badge, Retry button) use one shade darker
  `#0E7490` (5.4:1). The brand cyan stays the seed and the icon colour. Flutter's
  `textContrastGuideline`, tap-target and labelled-tap-target guidelines run in
  `accessibility_test.dart` for every state in both themes.
- **Large text**: at 1.3× on a 360 dp phone, *Mark all read* turns into an icon button (same
  label as tooltip and screen-reader text) so the app bar never overflows. Tested in EN and BN.
- **Screen readers**: one node per card (`MergeSemantics`), an `expanded` flag, a custom action
  for the swipe toggle, a live-region badge, and an announcement when a save rolls back.
- **No shimmer package**: ~60 lines with one `AnimationController` and a `ShaderMask`; it turns
  itself off when the OS asks to reduce motion.
- **Colours and spacing only from the theme.** `palette.dart` is the one file with colour
  literals; widgets use `ColorScheme`, `context.appColors` and `context.spacing`.
- **Bangla digits** everywhere a number is shown (badge, chip count, times), because
  easy_localization interpolates ASCII digits. Formal register (আপনি) throughout, matching the
  brief's sample text.

**Toolchain**
- **`material_ui` instead of `package:flutter/material.dart`.** Flutter 3.47+ moved Material into
  the `material_ui` package and deprecated the old import.
- **Localization delegates are set by hand** in `app.dart`. easy_localization 3.0.8 still hands out
  the deprecated `flutter_localizations` Material delegates, which `material_ui` widgets don't see,
  so switching to Bangla crashed with "No MaterialLocalizations found" (caught by the smoke test).
- **riverpod_lint without custom_lint.** riverpod_lint 3.x is an `analysis_server_plugin` enabled
  under `plugins:` in `analysis_options.yaml`, so `flutter analyze` runs its rules. Current
  riverpod_lint and custom_lint no longer resolve together. (CLAUDE.md lists custom_lint; this is
  the one stack deviation.)
- **`intl` not added after all.** It was approved for weekday names, but easy_localization already
  re-exports `DateFormat`, so a direct dependency would be unused.
- **SharedPreferences (legacy API)**, created once in `main()` and injected through an overridden
  provider so every consumer reads it synchronously.

## Testing

`flutter test` runs 114 tests, with no network:

| Area | File(s) |
|---|---|
| Mock API endpoints, one-shot faults, offline, seed date shifting | `test/core/network/mock_api_adapter_test.dart` |
| Repository: mapping, local merge, persistence, restart, failure mapping | `test/features/notices/data/` |
| `published_at` parsing | `test/features/notices/data/published_at_parser_test.dart` |
| Controller: optimistic, rollback, double tap, mark-all snapshot, refresh overlay, stale fetch | `test/features/notices/presentation/notices_controller_test.dart` |
| Filters, kept-visible, single expanded card | `test/features/notices/presentation/notice_filter_test.dart` |
| Screen: loading, empty, caught up, error → retry, expand/collapse, rollback + RETRY, mark-all, refresh failure, swipe + undo, attachment, Bangla, 1.3× text | `test/features/notices/presentation/notices_screen_test.dart` |
| Accessibility guidelines, light + dark | `test/features/notices/presentation/accessibility_test.dart` |
| Layer rules, colour literals | `test/architecture_test.dart` |
| Translations have identical keys, relative time, Bangla digits, theme | `test/core/` |

Widget tests use a gated `FakeNoticeRepository` (a `Completer` holds a call open, so "while saving"
is testable) and a frozen `Clock`.

## What I cut

- **Real attachments.** The chip only shows the file name; nothing is downloaded or opened.
- **Live-updating relative times.** "2 h ago" is computed on build and refreshes when the list
  does, not on a timer.
- **Per-category "Mark all read".** The endpoint is global, so the button marks everything even
  with a category chip selected.
- **Offline queue.** A save made offline fails and rolls back; it isn't queued for later.
- **Golden (screenshot) tests.** Layout is covered by widget and overflow tests instead; goldens
  are brittle across font/OS versions.

## What I'd do with more time

- A real backend client behind the same `NoticeRepository`, with retry/backoff for saves and a
  small outbox so offline reads sync later.
- Pagination and "new notices" push (FCM) with an in-app banner.
- Golden tests per state on a pinned font, run in CI.
- An integration test (`integration_test`) for the 30-second demo path on a real device.
- A real reachability check (HEAD to the API host, with the result cached) instead of
  interface-level connectivity plus a DNS lookup. The DNS check has no unit test, because it needs
  the real network.
- Localized `published_at` from the server in the user's time zone, plus a "today / earlier"
  section header.

## AI usage

Every prompt I gave the assistant, one by one, in order, each with a note on what it produced:
**[docs/AI_PROMPTS.md](docs/AI_PROMPTS.md)**. Standing instructions for the assistant:
[CLAUDE.md](CLAUDE.md).

| # | Prompt | Result |
|---|---|---|
| 1, 1a | Read the brief, plan, approve | `docs/PLAN.md`: 49 requirement IDs, 20 decisions |
| 2, 2a | Scaffold and core | theme, l10n, router, config, debug switches |
| 3 | Data layer and mock API | Dio adapter, repository, read-state store |
| 4 | State management | optimistic controller, rollback, double-tap guard |
| 5 | UI | the screen with loading, empty and error states |
| 6 | Bonus | category chips, swipe with undo, attachment chip |
| 7 | Polish and deliverables | README, CI, accessibility |
| 8–14 | Reviews, audits and fixes | strict review, interview notes, submission audits |
| 15 | Error state with internet | connectivity check confirmed with a DNS lookup |
| 16, 17 | Skeleton on Retry | loading checked before error; minimum 0.8 s skeleton |
| 18 | Audit of the failed-save rollback | already correct, no code change |
| 19 | README, analyze and format, AI log | this section and the log |
| 20–26 | Empty state, rollback checks, screenshots, demo video, README polish | docs and checks |

The assistant wrote most of the code and I reviewed it. Prompts 11 and 13 were long pasted texts (the
brief and an audit template). Their entries in the log are summaries, and are marked as such.

## Screenshots

All taken on one iPhone.

**30-second screen recording** (demo path above):
https://github.com/user-attachments/assets/4e52eaba-062f-4123-91c2-74b812b938b6



<table align="center">
  <tr>
    <td align="center"><img src="docs/screenshots/loading.png" width="200" alt="Loading"/><br/><sub>Loading</sub></td>
    <td align="center"><img src="docs/screenshots/notice_opened.png" width="200" alt="Notice opened"/><br/><sub>Notice opened</sub></td>
    <td align="center"><img src="docs/screenshots/swipe_mark_unread.png" width="200" alt="Swipe: mark unread"/><br/><sub>Swipe: mark unread</sub></td>
    <td align="center"><img src="docs/screenshots/caught_up.png" width="200" alt="All caught up"/><br/><sub>All caught up</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/error.png" width="200" alt="Error with Retry"/><br/><sub>Error with Retry</sub></td>
    <td align="center"><img src="docs/screenshots/debug_switches.png" width="200" alt="Debug switches"/><br/><sub>Debug switches</sub></td>
    <td align="center"><img src="docs/screenshots/dark.png" width="200" alt="Dark mode"/><br/><sub>Dark mode</sub></td>
    <td align="center"><img src="docs/screenshots/dark_debug.png" width="200" alt="Dark, Unread + General"/><br/><sub>Dark, Unread + General</sub></td>
  </tr>
</table>
