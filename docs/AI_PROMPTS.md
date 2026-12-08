# AI usage log

Every prompt I gave the AI assistant (Claude Code, model Claude Opus 5.5), in order and verbatim,
with a one-line note on what it produced. Follow-up prompts typed between the main prompts are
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
