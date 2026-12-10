# Strict review (Prompt 8)

Reviewer stance: a senior engineer at 10 Minute School grading the submission against
[the brief](Assessment_Brief.pdf) and [PLAN.md](PLAN.md). Evidence points at the code **after**
the fixes in the commit `fix: address review findings`. Before that commit, the ten issues below
were open.

## 1. Requirement audit

| ID | Requirement | Status | Evidence | Note |
|---|---|---|---|---|
| R1 | Repository fetches from a mock API (local JSON, 5 s delay) via a Dio adapter | **PASS** | `lib/core/network/mock_api_adapter.dart:23`, `lib/core/config/app_config.dart:10`, `lib/features/notices/data/notice_repository_impl.dart:27` |  |
| R2 | All / Unread filter chips | **PASS** | `lib/features/notices/presentation/widgets/filter_chips_row.dart:35`, `lib/features/notices/presentation/widgets/filter_chips_row.dart:43` |  |
| R3 | Unread count badge | **PASS** | `lib/features/notices/presentation/widgets/unread_badge.dart:11`, `lib/features/notices/presentation/widgets/notices_app_bar.dart:43` | Next to the title (the wireframe has none); the Unread chip also shows the count. |
| R4 | Pull to refresh | **PASS** | `lib/features/notices/presentation/notices_screen.dart:45`, `lib/core/widgets/state_view.dart:8` | Works on list, empty, caught-up and error states. |
| R5 | Optimistic mark-as-read on open | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:77`, `lib/features/notices/presentation/controllers/notices_controller.dart:131`, `lib/features/notices/presentation/controllers/notices_controller.dart:143` |  |
| R6 | Optimistic Mark all read | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:85`, `lib/features/notices/presentation/controllers/notices_controller.dart:96`, `lib/features/notices/presentation/controllers/notices_controller.dart:112` |  |
| R7 | Rollback when the mock save fails (both) | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:77`, `lib/features/notices/presentation/controllers/notices_controller.dart:131`, `lib/features/notices/presentation/controllers/notices_controller.dart:143` | Evidence as R5/R6; tests: `notices_controller_test.dart` groups markRead/markAllRead. |
| R8 | Double-tap protection | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:22`, `lib/features/notices/presentation/controllers/notices_controller.dart:27`, `lib/features/notices/presentation/widgets/notices_app_bar.dart:50` |  |
| R9 | Expands in place, no detail screen | **PASS** | `lib/features/notices/presentation/widgets/notice_card.dart:83`, `lib/core/router/app_router.dart:18` | Single `/` route only. |
| R10 | Read state survives restart | **PASS** | `lib/core/storage/read_state_store.dart:16`, `lib/features/notices/data/notice_mapper.dart:18`, `lib/features/notices/data/notice_repository_impl.dart:48` | Test: `notice_repository_impl_test.dart` 'survives a restart of the mock'. |
| R11 | Unread obvious without colour; read fades | **PASS** | `lib/features/notices/presentation/widgets/new_pill.dart:8`, `lib/features/notices/presentation/widgets/notice_card.dart:147`, `lib/features/notices/presentation/widgets/notice_card.dart:55` | Dot + 'New' word + bold + screen-reader prefix. |
| R12 | Instant open + badge counts down at once | **PASS** | `lib/features/notices/presentation/notice_actions.dart:29`, `lib/features/notices/presentation/controllers/derived_providers.dart:28` | Badge watches the derived count; widget test checks 2 → 1. |
| R13 | Kind rollback: unread again + snackbar Retry, no raw error | **PASS** | `lib/features/notices/presentation/notice_actions.dart:38`, `lib/features/notices/presentation/notice_actions.dart:58` | Also closes the card (wireframe) and announces to screen readers. |
| R14 | Skeleton placeholders | **PASS** | `lib/features/notices/presentation/widgets/notices_skeleton.dart:9`, `lib/core/widgets/skeleton.dart:7` |  |
| R15 | Unread filter friendly empty view | **PASS** | `lib/features/notices/presentation/notices_screen.dart:111` |  |
| R16 | Calm palette #0891B2 #E6F6FA #0F2530 #E5484D | **PASS** | `lib/core/theme/palette.dart:11`, `lib/core/theme/app_theme.dart:17` | Light text fills use #0E7490 for AA contrast (README). |
| R17 | Matches the wireframes | **PASS** | `lib/features/notices/presentation/widgets/notice_card.dart:104`, `lib/features/notices/presentation/widgets/category_visuals.dart:13` | Compared against rendered screenshots; differences (badge, language/debug actions) are requirements the wireframe doesn't draw. |
| S1 | Loading: skeleton visible for 5 s | **PASS** | `lib/features/notices/presentation/notices_screen.dart:92`, `lib/core/config/app_config.dart:10` |  |
| S2 | Empty state | **PASS** | `lib/features/notices/presentation/notices_screen.dart:73`, `lib/core/debug/debug_switches.dart:19` | Via Force empty instead of commenting out code (PLAN A4). |
| S3 | Error state + Retry, via internet off | **PASS** | `lib/features/notices/presentation/notices_screen.dart:84`, `lib/core/network/connectivity_interceptor.dart:9` |  |
| S4 | All three states visually verified | **PARTIAL** | local only | Verified on rendered test screenshots; device screenshots are for Hafizur to take. |
| D1 | 12 notices EN + BN, category/time/read flag | **PASS** | `assets/mock/notices.json:118` |  |
| D2 | No random errors; debug switch fails next load/save once | **PASS** | `lib/core/debug/debug_switches.dart:38`, `lib/core/debug/debug_switches.dart:45` |  |
| D3 | GET /notices | **PASS** | `lib/core/network/mock_api_adapter.dart:64` |  |
| D4 | GET /notices?filter=unread | **PASS** | `lib/core/network/mock_api_adapter.dart:66` |  |
| D5 | POST /notices/{id}/read | **PASS** | `lib/core/network/mock_api_adapter.dart:91` |  |
| D6 | POST /notices/read-all | **PASS** | `lib/core/network/mock_api_adapter.dart:79` |  |
| D7 | Read flags in memory, next GET reflects | **PASS** | `lib/core/network/mock_api_adapter.dart:98` |  |
| D8 | Read flags in local storage | **PASS** | `lib/core/storage/read_state_store.dart:39` |  |
| T1 | Latest stable Flutter, Dart 3 | **PASS** | `pubspec.yaml:22` | Flutter 3.50.2 / Dart 3.14.2. |
| T2 | Riverpod codegen, go_router, dio, freezed | **PASS** | `pubspec.yaml:37`, `pubspec.yaml:39`, `pubspec.yaml:58` |  |
| T3 | Feature folders; screens never import data | **PASS** | `test/architecture_test.dart:19`, `lib/main.dart:21` | Enforced by a test. |
| T4 | EN + BN via easy_localization, no hard-coded text | **PASS** | `lib/main.dart:25`, `test/core/l10n/translations_test.dart:19` | Fixed in this review: the meta line separator was concatenated in code. |
| T5 | Colours/spacing from theme; light + dark | **PASS** | `lib/core/theme/app_theme.dart:36`, `test/architecture_test.dart:44` | Enforced by a test for colour literals. |
| T6 | Mock data only, no keys | **PASS** | `lib/core/config/app_config.dart:9` |  |
| X1 | ≥ 3 meaningful commits | **PASS** | `git log --oneline` | 7 conventional commits. |
| X2 | analyze clean, formatted | **PASS** | `.github/workflows/ci.yaml` | CI runs both. |
| X3 | README: run, decisions, cuts, more time | **PASS** | `README.md:23`, `README.md:260` |  |
| X4 | AI prompt log | **PASS** | `docs/AI_PROMPTS.md:11` |  |
| X5 | Screenshots + 30 s recording | **FAIL** | `README.md` Screenshots section | Needs a real phone; placeholders are in the README. Hafizur's task. |
| X6 | Interview notes | **PASS** | `docs/INTERVIEW_NOTES.md` | `docs/INTERVIEW_NOTES.md` (not committed, by design). |
| B1 | Category filter chips | **PASS** | `lib/features/notices/presentation/controllers/derived_providers.dart:37` |  |
| B2 | Swipe read/unread with undo | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:80`, `lib/features/notices/presentation/notices_screen.dart:156`, `lib/features/notices/presentation/notice_actions.dart:107` | Uses the documented `/unread` contract extension. |
| B3 | Attachment chip | **PASS** | `lib/features/notices/presentation/widgets/attachment_chip.dart:8` | Display only. |
| C1 | Typed failures; no raw errors in UI | **PASS** | `lib/features/notices/domain/notice_failure.dart:5`, `lib/features/notices/data/notice_repository_impl.dart:66` |  |
| C2 | Refresh keeps data; failure → snackbar | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:59`, `lib/features/notices/presentation/notice_actions.dart:162` | From an empty list a failure shows the error view instead (nothing to keep). |
| C3 | Refresh mid-save keeps pending reads | **PASS** | `lib/features/notices/presentation/controllers/notices_controller.dart:164` |  |
| C4 | Language toggle; identical key sets; Bangla digits | **PASS** | `lib/core/widgets/language_toggle_button.dart:10`, `lib/core/l10n/bangla_digits.dart:22` |  |
| C5 | 48 dp targets; no overflow at 1.3× | **PASS** | `lib/features/notices/presentation/widgets/notices_app_bar.dart:63`, `test/features/notices/presentation/accessibility_test.dart:25` | Flutter guideline tests + overflow tests. |
| C6 | Repository/controller/widget tests | **PASS** | `test/features/notices/presentation/notices_controller_test.dart:148` | 111 tests. |
| C7 | CI workflow | **PASS** | `.github/workflows/ci.yaml:36` | Also checks generated code is current. |
| C8 | Generated files committed | **PASS** | `lib/features/notices/domain/notice.freezed.dart:6` |  |
| CL | CLAUDE.md stack: riverpod_lint/custom_lint | **PARTIAL** | `analysis_options.yaml:22` | riverpod_lint runs as an analyzer plugin; custom_lint can't be installed alongside it (README). |

Summary: 50 PASS, 2 PARTIAL (S4 device screenshots, custom_lint), 1 FAIL (X5 screenshots and
recording, which need a real phone).

## 2. Top 10 issues a reviewer would flag (most severe first), all fixed

| # | Area | Issue | Fix | Test |
|---|---|---|---|---|
| 1 | State bug | Swiping while a save was already in flight (double swipe, or during Mark all read) showed "Marked as read" + UNDO although the controller ignored it. The UI lied about state. | `NoticeActions._setRead` shows the Undo snackbar only if the optimistic change was actually applied. | `notices_screen_test.dart` "an ignored swipe shows no snackbar" |
| 2 | Race | The mock loaded its seed lazily and cached the *list*; two requests arriving before the first load finished each loaded a copy, and the later assignment threw away read flags the other had already set. | Cache the seed *Future* (`_notices ??= _loadSeed()`). | `mock_api_adapter_test.dart` "concurrent first requests share one seed" |
| 3 | l10n / platform | A phone set to `bn_BD` never got Bangla: EasyLocalization matched locales exactly against `bn`. iOS also didn't declare its localizations, so iOS wouldn't report Bangla to the app. | `useOnlyLangCode: true` in `main.dart`; `CFBundleLocalizations` (en, bn) in `Info.plist`. | Manual (platform locale resolution) |
| 4 | State / UX | If a refresh removed the last notice of the selected category, its chip disappeared while still selected, stranding the user on "Nothing here" with no chip to clear. | `presentCategories` always includes the selected category. | "a selected category stays selectable after it empties" |
| 5 | l10n gap | The card meta line was built as `'$time · $category'` in code, so word order and separator couldn't be translated. | `card.meta` key with named args in both JSON files. | `translations_test.dart` (key parity) + screen tests |
| 6 | State rule | A failed Mark all read could leave the open card expanded but unread, breaking the rule (PLAN A8) that an open card is a read card. | After a mark-all rollback, close the open card if it is unread again. | "mark-all rollback closes an open card that is unread again" |
| 7 | Architecture | `NoticeFilterState` and `DebugSwitchesState` had no value equality, so every assignment notified listeners and tests couldn't compare states. | Both are Freezed now (`copyWith`, `==`). | `debug_switches_test.dart` compares states |
| 8 | Testability | The repository fell back to `DateTime.now()` for a bad `server_time`, bypassing the injectable `Clock` used everywhere else. | `NoticeRepositoryImpl` takes `now`, wired to `clockProvider`. | Existing repository tests |
| 9 | Test gaps | No direct tests for the one-shot debug switches or for the connectivity interceptor ("Retry works after reconnecting"). | Added `debug_switches_test.dart` and `connectivity_interceptor_test.dart`. | Those files |
| 10 | Accessibility | The language toggle read as "বাং" / "EN" to screen readers. | `semanticsLabel` = "Switch to English" / "বাংলায় দেখুন"; tooltip no longer duplicates it. | `accessibility_test.dart` (labelled tap targets) |

### Checked and not an issue

- **Lost writes in `ReadStateStore`.** Two saves finishing together both read-modify-write the
  same key, but SharedPreferences updates its in-memory cache synchronously before the first
  `await`, so the second write sees the first.
- **Riverpod 3 auto-retry hiding the error state.** Already disabled with `retry: noRetry`.
- **Using a tile's `ref` after an await.** `NoticeActions` is built with the screen's ref, not a
  list tile's, so a tile scrolled away mid-save can't throw.
- **Stale refresh responses.** A generation counter drops responses from older fetches.

## 3. Verification

`flutter analyze` → no issues · `dart format --set-exit-if-changed .` → clean ·
`flutter test` → 111 tests pass.
