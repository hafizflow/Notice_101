# Notice 101 — Plan

Status: **approved** by Hafizur on 2026-12-09 (Prompt 1), including the `intl` dependency.
Sources: `docs/Assessment_Brief.pdf` (4 pages, 2 wireframe sheets) and `CLAUDE.md`. Where they disagree the brief wins; each conflict is listed in section 2.

Toolchain checked on 2026-12-08: Flutter **3.50.2** stable, Dart **3.14.2**.

---

## 1. Requirements checklist

### Must have (brief: "Must have")
| ID | Requirement | Phase |
|---|---|---|
| R1 | Notices are fetched through a repository from a mock API (local JSON, answered after a 5 s delay), via a Dio mock adapter | Data |
| R2 | List with **All / Unread** filter chips | UI |
| R3 | Unread count badge | UI |
| R4 | Pull to refresh | UI |
| R5 | Optimistic mark-as-read when a notice is opened | State |
| R6 | Optimistic **Mark all read** | State |
| R7 | Both R5 and R6 roll back if the mock save fails | State |
| R8 | Double-tap protection (single and mark-all) | State |
| R9 | Tapping a notice expands it in place to show the full text; no detail screen | UI |
| R10 | Read state survives an app restart (local storage) | Data |

### UI/UX requirements
| ID | Requirement | Phase |
|---|---|---|
| R11 | Unread is obvious without colour alone (bold title, "New" pill, leading dot, Semantics label); read items fade back | UI |
| R12 | Open + mark read is instant; the badge counts down at once | State/UI |
| R13 | Failed save rolls back kindly: item unread again, snackbar "Couldn't mark as read" + RETRY, no raw error | State/UI |
| R14 | Skeleton placeholders while loading | UI |
| R15 | Unread filter empty view: "You're all caught up" | UI |
| R16 | Design mood: calm, clear, scannable; palette #0891B2 #E6F6FA #0F2530 #E5484D | Scaffold/UI |
| R17 | Match the wireframes: title "Notices", "Mark all read" text action, wrapping chip row, card with category icon tile, title, "time · category", "New" on the right | UI |

### States (brief: "States")
| ID | Requirement | Phase |
|---|---|---|
| S1 | Loading: skeleton list, visible for the full 5 s mock delay | UI |
| S2 | Empty: "No notices yet" / "New notices from your school show up here" (megaphone in a tinted circle) | UI |
| S3 | Error: "Couldn't load notices" / "Check your connection and try again." + Retry; reachable by turning off the internet; Retry works after reconnecting | Data/UI |
| S4 | All three states visually verified (screenshots) | Polish (you) |

### Data & mock API
| ID | Requirement | Phase |
|---|---|---|
| D1 | 12 notices, English + Bangla, with category, time, read flag; all fictional | Data |
| D2 | No random errors; a debug switch makes the **next** load or save fail **once** | Data |
| D3 | `GET /notices` → `{ server_time, notices }` | Data |
| D4 | `GET /notices?filter=unread` → same shape, only unread | Data |
| D5 | `POST /notices/{id}/read` → `{ id, is_read: true }` | Data |
| D6 | `POST /notices/read-all` → `{ updated: <count> }` | Data |
| D7 | Read flags kept in memory in the mock; the next GET reflects a successful save | Data |
| D8 | Read flags also saved in local storage | Data |

### Stack & rules
| ID | Requirement | Phase |
|---|---|---|
| T1 | Latest stable Flutter, Dart 3 | Scaffold |
| T2 | flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed | Scaffold |
| T3 | `features/<name>/{data,domain,presentation}`; screens never import data | All |
| T4 | Bangla + English via easy_localization, no hard-coded user text | Scaffold/UI |
| T5 | Colours and spacing from the theme; light and dark mode | Scaffold/UI |
| T6 | Mock data only, no API keys | Data |

### Deliverables
| ID | Requirement | Phase |
|---|---|---|
| X1 | Git repo with ≥ 3 meaningful commits (plan: 8 conventional commits) | All |
| X2 | `flutter analyze` clean, code formatted | All |
| X3 | README: how to run, key decisions, what you cut, what you'd do with more time | Polish |
| X4 | AI usage log: every prompt, one by one, in a file (`docs/AI_PROMPTS.md`), linked from README | All |
| X5 | Screenshots of every screen on one phone + 30 s screen recording | Polish (you) |
| X6 | "Know every file" → `docs/INTERVIEW_NOTES.md` (not committed) | Interview prep |

### Bonus
| ID | Requirement | Phase |
|---|---|---|
| B1 | Category filter chips | UI (wireframes already show Exams/Classes, so built in Phase 4) |
| B2 | Swipe to mark read or unread, with Undo | Bonus |
| B3 | Attachment chip when a notice has a link | Bonus |

### From CLAUDE.md (extra quality bar)
| ID | Requirement | Phase |
|---|---|---|
| C1 | Typed sealed failures across layers; UI never shows `e.toString()` / DioException | Data/UI |
| C2 | Refresh keeps data on screen; refresh error → snackbar, not full error view | State/UI |
| C3 | Refresh finishing mid-save keeps pending optimistic reads | State |
| C4 | Language toggle in app bar; EN/BN key sets identical; Bangla digits | Scaffold/UI |
| C5 | 48 dp tap targets; no overflow at 1.3× text scale | UI/Polish |
| C6 | Tests: repository, controller, widget (loading/empty/error/caught-up/expand) | All |
| C7 | CI: analyze, format check, test | Polish |
| C8 | Generated files committed | All |

---

## 2. Ambiguities and conflicts → recommended decisions

| # | Issue | Recommendation | Why |
|---|---|---|---|
| A1 | **12 notices** (Data) vs **5** in the sample JSON | Keep the 5 verbatim (Bangla fixed), add 7 fictional ones (classes/exams/general/payments, some read, 2 with `link`) | Meets "12" and keeps the reviewer's sample recognisable |
| A2 | **5 s** delay (States) vs **"about half a second"** (Mock API) | GET = 5 s, POST = 600 ms, both in `AppConfig`; tests use 0 | The States section is explicit and testable ("verify skeleton remains visible during those 5 seconds"). 5 s on a save would make the optimistic UX pointless to demo |
| A3 | **"Turn off the internet"** to see Error, but the API is mocked | `ConnectivityInterceptor` (connectivity_plus) rejects requests with `DioExceptionType.connectionError` when offline → mapped to `NoticeFailure.network` | The real-world test the brief asks for works. Caveat documented: connectivity_plus reports the interface, not true reachability |
| A4 | **Empty state by "commenting out the mock response"** | `DebugSwitches.forceEmpty` returns `notices: []` from the same endpoint | Same code path, no code edits needed to demo; README says how |
| A5 | **`published_at` is time-only** (`"09:45:00"`) | Accept `HH:mm:ss` (= that time on `server_time`'s date) **or** ISO-8601. Mock sends `server_time = now`. If a time-only value would land after `server_time`, it is taken as the previous day. The 7 new notices use ISO-8601 so we get "Yesterday" / "Mon" like the wireframe | Time-only can't be placed on a calendar without an anchor; `server_time` is the only one in the contract. The roll-back rule stops "in 3 h" future times |
| A6 | **Swipe to unread** but no unread endpoint | Add `POST /notices/{id}/unread` → `{ id, is_read: false }` to the mock, documented as a contract extension; same optimistic/rollback rules | The bonus is otherwise impossible to do honestly |
| A7 | Unread persistence vs CLAUDE.md merge rule `server || localReadIds` | With B2, a seed-read notice marked unread would turn read again after restart. Store **overrides** (`id → bool`) in `ReadStateStore`; merge = `localOverride ?? server`. Without B2 this behaves exactly like the OR rule | **Conflict with CLAUDE.md**, needed only for the bonus |
| A8 | Rollback wireframe shows the failed card **collapsed** with "New" again | Rollback restores the exact pre-tap state: unread **and** collapsed | Matches the wireframe and is a true "undo"; Retry re-opens nothing, it only re-saves |
| A9 | Wireframe has no visible badge; brief requires one | Count badge next to the "Notices" title + count inside the Unread chip ("Unread 2") | Satisfies R3 without fighting the layout |
| A10 | Unread filter + opening a notice: it becomes read and would vanish while you read it | Items read during the current Unread view stay visible ("sticky") until the filter changes or a refresh | Avoids the list jumping under your finger |
| A11 | Mark all read when a category chip is active | Marks **all** notices (endpoint is global); label stays "Mark all read" | Matches the contract; a per-category variant needs a new endpoint |
| A12 | Mark all read while a single save is in flight | Snapshot flags; on failure restore only items mark-all changed, never items with a confirmed single save | No "flip back" of a save that actually succeeded |
| A13 | Unread badge scope | Counts all unread, ignores category filter | A badge that changes with filters is confusing |
| A14 | One card open or many | One at a time (`expandedNoticeId`) | Matches the wireframe, keeps the list scannable; multiple would be a `Set` if wanted |
| A15 | Wireframe "Fee reminder · General" but categories include `payments` | Use `payments` for fee notices, with its own label/icon | Data has the category; the wireframe is a sketch |
| A16 | Broken Bangla in the PDF ("পরিবর্ত ন", "ছু টির", "নতু ন", "থাকু ন") | Fix to পরিবর্তন, ছুটির, নতুন, থাকুন | PDF text extraction artefacts |
| A17 | Unknown category from the server | `NoticeCategory.unknown` with a generic icon and "General"-style label | Robust to new server values |
| A18 | go_router with only one screen | Keep (CLAUDE.md stack), single `/` route | Cheap, and it's where a deep link would go |
| A19 | Dark mode trigger | Follow the system; debug sheet has a theme override for screenshots | Brief says "light and dark mode"; system default is standard |
| A20 | "AI usage log in the README" vs "prompts in a file" | Prompts in `docs/AI_PROMPTS.md`; README has a short AI usage section linking to it | Satisfies both readings |

**Packages not in CLAUDE.md I'd like to add (need your OK):** `intl` as a direct dependency (already pulled in by easy_localization) for `DateFormat` weekday names. `flutter_localizations` comes from the SDK. No shimmer package: the skeleton shimmer is ~40 lines with an `AnimationController` + `ShaderMask`.

---

## 3. Folder / file tree

```
notice_101/
  CLAUDE.md
  README.md
  analysis_options.yaml
  pubspec.yaml
  .github/workflows/ci.yaml
  docs/{Assessment_Brief.pdf, PLAN.md, AI_PROMPTS.md}   (INTERVIEW_NOTES.md, not committed)
  assets/mock/notices.json
  assets/translations/{en.json, bn.json}
  lib/
    main.dart                         # bindings, EasyLocalization, SharedPreferences, ProviderScope overrides
    app.dart                          # MaterialApp.router, themes, locale
    core/
      config/app_config.dart          # getDelay, postDelay, flags
      debug/debug_switches.dart       # @riverpod notifier: failNextLoad, failNextSave, forceEmpty (+ consume)
      debug/debug_sheet.dart          # kDebugMode bottom sheet
      network/dio_provider.dart
      network/connectivity_interceptor.dart
      network/mock_api_adapter.dart   # HttpClientAdapter, in-memory flags, routes, 404
      storage/shared_prefs_provider.dart
      storage/read_state_store.dart
      error/app_exception.dart        # DioException -> AppException (network/server/unknown)
      l10n/relative_time.dart         # "2 h ago", "Yesterday", weekday
      l10n/bangla_digits.dart
      l10n/locale_x.dart
      router/app_router.dart
      theme/{app_theme.dart, app_colors.dart, app_spacing.dart, palette.dart}
      widgets/{skeleton.dart, state_view.dart}
    features/notices/
      domain/
        notice.dart                   # freezed Notice
        localized_text.dart
        notice_category.dart          # enum + unknown
        notice_failure.dart           # sealed: network | server | notFound? | unknown
        notice_repository.dart        # abstract + abstract-typed provider (overridden at bootstrap)
      data/
        notice_dto.dart               # json_serializable, snake_case
        notices_response_dto.dart
        published_at_parser.dart
        notice_remote_data_source.dart
        notice_repository_impl.dart
        notice_data_providers.dart
      presentation/
        controllers/notices_controller.dart     # AsyncNotifier
        controllers/mark_read_outcome.dart      # sealed: success | rolledBack | ignored
        controllers/notice_filter.dart          # Notifier
        controllers/expanded_notice.dart        # Notifier
        controllers/derived_providers.dart      # visibleNotices, unreadCount
        notices_screen.dart
        widgets/{notices_app_bar.dart, filter_chips_row.dart, notice_card.dart,
                 new_pill.dart, category_icon.dart, attachment_chip.dart,
                 notices_skeleton.dart, notices_list.dart}
  test/
    core/ (mock_api_adapter, relative_time, bangla_digits, read_state_store)
    features/notices/data/ (repository merge/mapping/failures, published_at parser)
    features/notices/presentation/ (controller, filter, widgets)
    helpers/ (fake_notice_repository.dart, pump_app.dart)
```

### Provider graph (A → B means A depends on B)

```
sharedPreferencesProvider  (overridden in main)
appConfigProvider
debugSwitchesProvider
connectivityProvider
mockSeedProvider ─→ (rootBundle asset)

mockApiAdapterProvider ─→ appConfig, debugSwitches, mockSeed        [keepAlive: holds in-memory flags]
dioProvider            ─→ mockApiAdapter, connectivity (ConnectivityInterceptor)
readStateStoreProvider ─→ sharedPreferences
noticeRemoteDataSourceProvider ─→ dio
noticeRepositoryImplProvider   ─→ remoteDataSource, readStateStore     (data)

noticeRepositoryProvider : NoticeRepository  (domain, throws by default)
      └─ overridden in main.dart with noticeRepositoryImplProvider   ← the only place data meets presentation

noticesControllerProvider (AsyncNotifier)  ─→ noticeRepository
noticeFilterProvider (Notifier)
expandedNoticeIdProvider (Notifier)
visibleNoticesProvider ─→ noticesController, noticeFilter
unreadCountProvider    ─→ noticesController
NoticesScreen widgets  ─→ visibleNotices, unreadCount, noticeFilter, expandedNoticeId, noticesController(.notifier)
```

---

## 4. Phase plan

| Phase | Prompt | Content | Commit |
|---|---|---|---|
| 1 Scaffold | 2 | flutter create, packages, lints, theme + extensions, l10n + relative time + Bangla digits, router, bootstrap, README skeleton, AI_PROMPTS (1–2), PLAN.md | `chore: scaffold project with theme, l10n and routing` |
| 2 Data | 3 | seed JSON, domain, mock adapter, connectivity interceptor, debug switches, ReadStateStore, DTOs, repository, tests | `feat(notices): add mock API, repository and read-state persistence` |
| 3 State | 4 | controller, outcomes, in-flight guards, refresh overlay, filter/expanded/derived providers, tests | `feat(notices): optimistic read state with rollback` |
| 4 UI | 5 | app bar, chips (incl. categories), card, all states, refresh, snackbars, debug sheet, widget tests | `feat(notices): notice board screen with all states` |
| 5 Bonus | 6 | swipe read/unread + Undo (+ unread endpoint), attachment chip | `feat(notices): category filters, swipe actions and attachment chip` |
| 6 Polish | 7 | a11y, dead code, layering grep, CI, README | `docs: README, CI and polish` |
| 7 Review | 8 | PASS/PARTIAL/FAIL audit + top 10 fixes | `fix: address review findings` |
| 8 Interview | 9 | `docs/INTERVIEW_NOTES.md` (uncommitted) | — |
