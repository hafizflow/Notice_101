# AI usage log

Every prompt I gave the AI assistant (Claude Code for prompts 1–14, then the Cursor agent for 15 onward),
in order and verbatim, with a one-line note on what it produced. Two entries (11 and 13) were long
pasted texts, the brief and an audit template, and are summarised in square brackets instead. Follow-up prompts typed between the main prompts are
logged too (numbered like `1a`).


Standing instructions for the assistant live in [`CLAUDE.md`](../CLAUDE.md).

---

## Prompt 1 — Plan (2026-12-09)

```
Read CLAUDE.md and docs/Assessment_Brief.pdf fully, including the wireframe images.
Don't write code yet. Give me:
1. A requirements checklist covering every Must have, every UI/UX requirement, every state, every deliverable and the bonus items, each with an ID (R1, R2, ...).
2. The ambiguities and conflicts you find in the brief (e.g. 12 notices vs 5 in the sample, 5 s vs "about half a second" delay, "turn off internet" while the API is mocked, published_at being time-only, swipe-to-unread with no unread endpoint), each with the decision you recommend and why.
3. The folder/file tree you will create, and the provider graph (which provider depends on which).
4. The phase plan matching my next prompts: scaffold, data, state, UI, bonus, polish.
Save the checklist and decisions to docs/PLAN.md once I approve.
```

**Produced:** a draft plan with 49 requirement IDs, 20 ambiguity decisions (A1–A20), the file tree,
the provider graph and the 8-phase plan.

## Prompt 1a — Follow-up (2026-12-09)

```
approved
```

**Produced:** saved the plan as `docs/PLAN.md` (including the extra `intl` dependency) and started Phase 1.

## Prompt 2 — Scaffold + core (2026-12-09)

```
Phase 1: scaffold and core. Follow CLAUDE.md.
- flutter create (org com.tenms.notice101, android + ios only). Run git init if needed.
- Add the stack packages with flutter pub add. Set up build_runner, riverpod_lint/custom_lint, and strict analysis_options (flutter_lints + strict-casts, strict-inference, strict-raw-types, prefer_const, require_trailing_commas).
- core/theme: AppTheme light/dark from the palette, plus ThemeExtensions AppSpacing and AppColors (unread accent, faded read text, skeleton base/highlight).
- core/l10n: easy_localization with en.json and bn.json (all the strings the screens will need), a relative-time helper ("2 h ago", "Yesterday", weekday) and Bangla digits for the BN locale.
- core/router: go_router with a single NoticesScreen route (placeholder screen for now).
- main.dart bootstrap: initialise SharedPreferences and expose it through an overridden provider.
- .gitignore, a README skeleton, and docs/AI_PROMPTS.md with prompts 1–2 logged.
Run build_runner, analyze, format. Then commit: "chore: scaffold project with theme, l10n and routing".
```

**Produced:** Flutter 3.50.2 project (android + ios), stack packages, strict analysis with the
riverpod_lint analyzer plugin, light/dark theme with `AppSpacing`/`AppColors`, EN/BN translations,
relative time + Bangla digits, go_router, SharedPreferences bootstrap, README skeleton, this log,
and 15 tests.

## Prompt 2a — Follow-up (2026-12-09)

```
I have to go, can you complete all the phase and complete the project on you own. I will check it in the morning. Now I have to go to sleep. I give you all the access you need. Just complete it and save the project in  Dev/DevFlutter in my computer
```

**Produced:** the assistant ran Prompts 3–9 below back to back without a review pause, recording
every judgement call in README "Key decisions" and in the notes here.

## Prompt 3 — Data layer + mock API (2026-12-09)

```
Phase 2: data layer. Follow CLAUDE.md.
- assets/mock/notices.json: keep the 5 notices from the brief exactly as given, and add 7 more fictional ones (EN + BN, mix of categories, read/unread, a couple with an optional "link" field for the attachment-chip bonus). Correct any broken Bangla characters left by the PDF copy.
- domain: Notice (freezed) with LocalizedText title/body, NoticeCategory enum with an unknown fallback, NoticeRepository abstract (fetchNotices({unreadOnly}), markRead(id), markAllRead()), and a sealed NoticeFailure (network, server, unknown).
- core/network: MockApiAdapter implementing HttpClientAdapter, with all 4 endpoints from the contract, in-memory read flags, configurable delays from AppConfig, and a 404 for unknown ids. ConnectivityInterceptor using connectivity_plus.
- core/debug: DebugSwitches notifier (failNextLoad, failNextSave, forceEmpty), each one-shot except forceEmpty.
- core/storage: ReadStateStore (shared_preferences, stores a set of read ids).
- data: NoticeDto (json_serializable, snake_case), NoticeRemoteDataSource (Dio), NoticeRepositoryImpl (DTO→entity mapping, local read merge, DioException → NoticeFailure mapping, persisting read ids after a successful save). Parse published_at as HH:mm:ss on the server_time date OR ISO-8601.
- Unit tests: mock adapter endpoints, repository merge, persistence, failure mapping, published_at parsing.
Run codegen, tests, analyze, format. Log the prompt. Commit: "feat(notices): add mock API, repository and read-state persistence".
```

**Produced:** 12-notice seed (brief's 5 with fixed Bangla + 7 new, 2 with links), freezed domain,
sealed failures, `MockApiAdapter` (4 endpoints, one-shot faults, seed date shifting),
`ConnectivityInterceptor`, `DebugSwitches`, `ReadStateStore` (stores read/unread overrides, per
PLAN A7, instead of a plain id set), DTOs, repository with merge + failure mapping, and 31 new tests.

## Prompt 4 — State management (2026-12-09)

```
Phase 3: presentation state (no widgets yet). Follow CLAUDE.md.
- NoticesController (@riverpod AsyncNotifier): load, refresh (keeps the previous data while loading), markRead(id) and markAllRead(), both optimistic with rollback. Return a sealed outcome (success / rolledBack / ignored) so the UI decides on the snackbar.
- Double-tap guard with an in-flight id set. A mark-all-read in-flight flag. Pending optimistic reads are overlaid on a refresh that completes mid-save.
- NoticeFilter notifier (All/Unread + optional category). Derived providers: visibleNotices, unreadCount, expandedNoticeId (single card open at a time; say if you'd allow multiple and why).
- Tests with ProviderContainer and a fake repository: optimistic update, rollback on failure, the item becomes unread again, the badge count goes back up, double tap fires one request, mark-all rollback restores the exact previous flags, the filter interacts correctly with mark read.
Run tests, analyze, format. Log the prompt. Commit: "feat(notices): optimistic read state with rollback".
```

**Produced:** `NoticesController` (optimistic markRead/markAllRead with sealed `SaveOutcome`,
in-flight guards, pending-read overlay on refresh, stale-response guard, no Riverpod auto-retry),
`MarkAllInFlight`, `NoticeFilter` (All/Unread + category, keeps opened notices visible in Unread),
`ExpandedNoticeId` (one card at a time, reasoning in its doc comment), `visibleNotices` and
`unreadCount`, plus 25 tests with a gated fake repository.

## Prompt 5 — UI (2026-12-09)

```
Phase 4: the screen. Match the wireframes in the brief closely. Follow CLAUDE.md.
- App bar: "Notices" title, unread count badge, a "Mark all read" action (disabled while in flight or when there are 0 unread), a language toggle (EN/বাং), and a debug icon only in kDebugMode that opens a bottom sheet with the DebugSwitches.
- Filter chips: All / Unread (with count) and category chips (Exams, Classes, ...) in a wrapping row.
- NoticeCard: category icon, title, "time · category", a "New" pill + dot + bold title for unread, faded when read, Semantics label. Tapping expands it in place with AnimatedSize to show the full body and marks it read immediately. Tapping again collapses it.
- States: shimmer-style skeleton list (no extra package unless you justify it), empty "No notices yet", Unread-filter empty "You're all caught up", error view "Couldn't load notices" with Retry. All visible and working with the 5 s delay.
- RefreshIndicator pull to refresh, working on the empty and error states too (AlwaysScrollableScrollPhysics).
- Rollback snackbar: "Couldn't mark as read" + RETRY (calls markRead again). Mark-all failure gets its own message. No raw errors anywhere.
- Light and dark, EN and BN checked. No overflow at 1.3× text scale.
- Widget tests for loading, empty, caught-up, error→retry, and tap-to-expand-marks-read.
Run tests, analyze, format. Log the prompt. Commit: "feat(notices): notice board screen with all states".
```

**Produced:** the notices screen (app bar with badge, Mark all read, language toggle, debug sheet;
wrapping filter chips; expanding `NoticeCard`; skeleton/empty/caught-up/filtered-empty/error
states; pull to refresh everywhere; rollback, mark-all and refresh snackbars; screen-reader
announcement on rollback), a package-free shimmer, a theme-mode override in the debug sheet, and
15 widget tests including 1.3× text on a 360 dp phone in EN and BN. Fixes found on the way: the
app-bar actions overflowed at 1.3× (Mark all read becomes an icon button there), and component
text styles had no font size (theme now merges the typography geometry).

## Prompt 6 — Bonus (2026-12-09)

```
Phase 5: bonus items. Keep each one small and well tested.
1. Category filter chips (if not already done).
2. Swipe to mark read/unread with an Undo snackbar. The API has no unread endpoint: add POST /notices/{id}/unread to the mock, document it in the README as a contract extension, and keep the same optimistic/rollback rules.
3. Attachment chip when a notice has a link (show only, no real network call).
Run tests, analyze, format. Log the prompt. Commit: "feat(notices): category filters, swipe actions and attachment chip".
```

**Produced:** (1) category chips were already done in Phase 4. (2) `POST /notices/{id}/unread`
through mock, data source, repository (persists an explicit unread) and controller
(`markUnread`, same optimistic/rollback/double-tap rules); swipe either way on a card with an Undo
snackbar, a separate failure message, and a screen-reader custom action for the same toggle;
README documents the contract extension. (3) display-only `AttachmentChip` in the opened card.
8 new tests.

## Prompt 7 — Polish + deliverables (2026-12-09)

```
Phase 6: polish and deliverables.
- Accessibility pass: semantics, tap targets, contrast in both themes, screen-reader announcement on rollback.
- Remove dead code and TODOs. Make sure presentation never imports data (grep it and show me).
- Add a GitHub Actions workflow: flutter analyze, dart format --set-exit-if-changed, flutter test.
- README: overview, how to run (flutter version, pub get, build_runner, run), how to trigger each state (debug sheet + airplane mode + forceEmpty), architecture diagram (text), key decisions with trade-offs, what I cut, what I'd do with more time, a link to docs/AI_PROMPTS.md, and a screenshots section with placeholders for: Notices, Notice opened, Save failed, Loading, Empty, Error, Caught up, Dark mode, Bangla.
- Final run: flutter analyze (0 issues), format check, all tests green.
Log the prompt. Commit: "docs: README, CI and polish".
```

**Produced:** contrast fixes found by computing WCAG ratios (light primary for text-bearing fills
`#0E7490`, readable faded text, opacity only on the icon tile), one merged semantics node per card
(the guideline test caught an unlabelled tap node), Flutter accessibility guideline tests for every
state in both themes, `test/architecture_test.dart` enforcing the layer rules
(`grep -rn import lib/features/notices/presentation | grep /data/` → 0 matches), removal of unused
`cupertino_icons`, `flutter_localizations` and `intl`, a failed refresh from an empty list now shows
the Error view, the CI workflow (also checks generated code is current, which caught a stale
provider hash), and the full README.

## Prompt 8 — Strict review (2026-12-09)

```
Act as a strict senior reviewer at 10 Minute School grading this submission.
Go through every item in docs/PLAN.md and the brief, and mark each one PASS / PARTIAL / FAIL with the file and line as evidence.
Then list the top 10 issues a reviewer would flag (architecture, state bugs, race conditions, l10n gaps, theme leaks, test gaps), ordered by severity. Fix them, then re-run analyze/format/tests. Commit: "fix: address review findings".
```

**Produced:** [docs/REVIEW.md](REVIEW.md): 53 audited items (50 PASS, 2 PARTIAL, 1 FAIL: device
screenshots/recording) with file:line evidence, and 10 fixed issues: swipe feedback when a save is
ignored, a seed-loading race in the mock, Bangla not picked from `bn_BD` / iOS localizations, a
stranded category chip, the meta line built outside l10n, mark-all rollback leaving an unread card
open, filter/debug states without value equality, the repository bypassing the clock, missing
tests for debug switches and the connectivity interceptor, and the language toggle's
screen-reader label. 7 new tests.

## Prompt 9 — Interview prep (2026-12-09)

```
Walk me through the project file by file, in dependency order. For each file: what it does, why it exists, and one question an interviewer could ask about it with a good answer. Then give me the 10 hardest questions about the optimistic update + rollback flow, the mock adapter, and the layering rules, with answers. Write it to docs/INTERVIEW_NOTES.md and do not commit it.
```

**Produced:** `docs/INTERVIEW_NOTES.md` (git-ignored, not committed): a 60-second pitch, every file
in dependency order with what/why/one interview Q&A, the 10 hardest questions on optimistic
update + rollback, the mock adapter and layering, and likely follow-ups.

## Prompt 10 — Job-fit and submission audit (2026-12-09)

```
Junior Product Engineer (Flutter) at 10 Minute School: I pasted the full job description (Flutter/Dart, Riverpod preferred, REST/JSON/local persistence, Git, responsible AI use, clean architecture as a nice-to-have).

I give you the job description and assignment for the job placement. Please check my project if everything is right and also check this match all the critariya so that i have a good chance to get into the next round
```

**Produced:** an audit of the repo against the brief and the job description. Re-ran analyze (clean),
format (clean) and all 111 tests (pass). Findings: the code meets every Must have and all three bonus
items; the open items are submission hygiene (no screenshots or 30 s recording, a stray
`notice_101.bundle` and a non-conventional last commit, uncommitted `pubspec` change, no git remote).

## Prompt 11 — Check every feature in the brief (2026-12-09)

```
[Pasted the full Notice 101 brief and mock data.]

Just take a look in my project. Check every asking feature in the assignment completed perfectly or not.
```

**Produced:** a feature-by-feature checklist against the brief (all features done; analyze, format and 111 tests pass) and five problems: missing screenshots/recording, docs ignored by git, uncommitted pubspec change, brief's 0.5 s vs 5 s conflict, minor stack deviations.

## Prompt 12 — Fix the problems (2026-12-09)

```
can you fix the problem one by one
```

**Produced:** restored `docs/` tracking, committed the pubspec SDK bump, documented the 0.5 s vs 5 s brief conflict in the README, added 2 of the 9 screenshots. The
recording and the other screenshots are still to do (needs a device).

## Prompt 13 — Complete assignment audit (2026-12-09)

```
[Pasted "Notice 101 – Complete Assignment Audit": act as a senior Flutter engineer and strict evaluator;
audit the existing project against the original assignment without modifying files. Cover every
requirement (core functionality, optimistic updates and rollback, mock API and repository, UI states,
technology requirements, deliverables), inspect every file in lib/, trace UI -> provider -> repository ->
mock API -> storage, hunt for bugs and race conditions, run pub get / build_runner / format / analyze /
test, and produce a report with sections A-I (overall score, requirement checklist, critical problems,
incomplete features, architecture, UI/UX, testing results, submission checklist, prioritized action plan).
Be strict; do not invent problems; do not modify any files.]
```

**Produced:** the audit report: 86/100, all automated checks green (111 tests), and a prioritized plan.
Findings: stray `notice_101.bundle`, Retry after rollback not reopening the card, missing screenshots
and recording, placeholder README text. The full pasted text was not stored here (very long).

## Prompt 14 — Complete the fixes (2026-12-09)

```
Can you complete the fixes one by one.
```

**Produced:** removed the committed git bundle and ignored `*.bundle`; Retry now redoes the whole tap
(reopens the card and keeps it visible under the Unread filter) with 2 tests that fail without the
fix; README now states the Flutter version requirement and that `?filter=unread` is supported but
unused; this log. Screenshots and the recording need a device and are still open.

## Prompt 15 — Error state despite having internet (2026-12-09)

```
I have internet but still see this
```
(Attached: simulator screenshot of the "Couldn't load notices" error view.)

**Produced:** root cause found with a temporary probe: connectivity_plus returned `[none]` on the iOS
simulator while the Mac was online, so `ConnectivityInterceptor` rejected every request. `isOnline` now
double-checks a `none` with a 3 s DNS lookup, so airplane mode still shows the Error state.

## Prompt 16 — Skeleton on Retry (2026-12-09)

```
I open the app when there is no internet. And the internet come and I tap retry. After 1-2 second I see the data. But if there is internet I want the shimmer when tap retry
```

**Produced:** root cause: Riverpod keeps the previous error on the state while a retry loads, and
`_NoticesBody` checked `hasError` before loading, so the Error view stayed up instead of the skeleton.
Loading is now checked first. Added a widget test (failed before the fix) for Retry showing the skeleton.

## Prompt 17 — Skeleton on Retry while offline (2026-12-09)

```
If there are no internet tapping the retry button won't show the shimmer
```

**Produced:** offline the request fails in milliseconds, so the loading state was never visible.
`retry()` now keeps the skeleton for at least `AppConfig.minRetryLoading` (800 ms; overlaps a slow
load rather than adding to it; zero in tests). Added a widget test and a `config` param on the test helper.

## Prompt 18 — Audit: failed save rolls back kindly (2026-12-09)

```
A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. No raw error.

Is this task applied properly, if not do this
```

**Produced:** an audit of the rollback path (controller, actions, strings, tests) against this brief line.
It is implemented correctly, so no code changed. One note: Flutter 3.29+ snackbars with an action persist
until dismissed (`persist` defaults to true when `action != null`).

## Prompt 19 — README, analyze and format, AI log (2026-12-09)

```
flutter analyze clean, code formatted.
README: how to run, key decisions, what you cut, and what you would do with more time.
AI usage log in the README: All prompts in a file one by one.

can you do this 3 task properly
```

**Produced:** confirmed `flutter analyze` (no issues) and `dart format` (0 changes). Brought the README up
to date: test count 114, the DNS connectivity check and Retry skeleton as key decisions, the
reachability item under "more time", and an AI usage index table. Marked the two non-verbatim log entries.

## Prompt 20 — Is the Mock API made properly? (2026-12-09)

```
Mock API
You do not need a real server. Build a small fake API that answers after about half a second, so your loading state is visible.
Use a Dio mock adapter or a plain fake class, whichever you prefer.
Call Returns Notes
GET /notices 200 with { server_time, notices: [...] } All notices
GET /notices?filter=unread 200 with the same shape Only notices with is_read: false
POST /notices/{id}/read 200 with { id, is_read: true } Marks one notice as read
POST /notices/read-all 200 with { updated: <count> } Marks all notices as read

is this thing properly made in my project. Just tell me
```

**Produced:** a read-only check of `MockApiAdapter` against the brief's four calls. All match; no code changed.

## Prompt 21 — Commit message (2026-12-09)

```
give me a short and effective commit message
```

**Produced:** one commit message covering the uncommitted connectivity and Retry-skeleton fixes plus docs.

## Prompt 22 — Empty state check (2026-12-09)

```
Comment out the Mock API response to trigger the empty state. check this done or not ?
```

**Produced:** confirmed it is done through `DebugSwitches.forceEmpty` (PLAN A4), not literal commenting; no code changed.

## Prompt 23 — Failed-save rollback offline (2026-12-09)

```
Please make sure this "A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. No raw error." work properly. Now I see when there is no internet after the notification load. If I tap any notification it don't expend. And very first expend the unexpend happend for the clicked notification. Also the read number change and unchange very quickly. All this happen where there is no internet. Also see no snackbar
```

**Produced:** failed saves now hold the optimistic state for `minOptimisticVisible` (600 ms) before rolling back, so the card and count no longer flash. The snackbar is shown before the screen-reader announcement, which is now fire-and-forget so it can't block it.

## Prompt 24 — README screenshot layout (2026-12-09)

```
This is my other project readme. Just follow how the image align in that readme and make my own readme like that. I will provide you the image '/Users/hafiz/Desktop/image'. My readm's other things should be same as before
```
(The pasted text was another project's README, summarised here: a centred 4-column HTML table of 200px screenshots.)

**Produced:** copied the 8 screenshots into `docs/screenshots/` and replaced the README Screenshots section with a centred 4×2 HTML table with captions. Nothing else in the README changed.

## Prompt 25 — Add demo video (2026-12-09)

```
'/Users/hafiz/Downloads/video.mp4' want to upload this video as per requirement
```

**Produced:** copied the screen recording to `docs/demo.mp4` (the brief's screen-recording deliverable) and linked it from the README Screenshots section.

## Prompt 26 — Improve README against the brief (2026-12-09)

```
make the overall readme better accroding to the assignement instruction '/Users/hafiz/Downloads/Assessment Brief.pdf' and make it better /ui-ux-pro-max:design
```

**Produced:** README gets a hero screenshot row, an "At a glance" stack table, a 30-second demo path, a "Brief coverage" table mapping each requirement to code, and a fixed Screenshots intro (stray "." removed, recording link tidied). Existing sections are unchanged.

## Prompt 27 — Fix commit author (2026-12-10)

```
I use my big brother's claude to do a coding assignment. It shows his github in the contributor. Can you replace "Arifur Rahman" commit withh "Hafizur Rahman"
```

**Produced:** rewrote the local git history so the 8 commits under the other author now use Hafizur Rahman's name and email; files, dates and commit messages unchanged. Force-push left for confirmation.

## Prompt 28 — Force-push the rewritten history (2026-12-10)

```
yes, force push it
```

**Produced:** force-pushed the rewritten `main` to GitHub.

## Prompt 29 — Fix name in docs (2026-12-10)

```
change "Arif" to "Hafizur" in the docs too and push
```

**Produced:** replaced "Arif" with "Hafizur" in `docs/PLAN.md` and `docs/REVIEW.md`, then committed and pushed.

## Prompt 30 — Commit message (2026-12-10)

```
give me a commit message
```

**Produced:** suggested a commit message for the pending prompt log update.
