# Notice 101

A single-screen notice board for students, built for the 10 Minute School Flutter assessment
([brief](docs/Assessment_Brief.pdf)). Unread notices stand out, tapping a notice expands it in
place and marks it read straight away, and a failed save rolls back kindly with a Retry snackbar.

> 🚧 Work in progress. Sections marked *TODO* are filled in as the phases land
> (see [docs/PLAN.md](docs/PLAN.md)).

## How to run

Requirements: Flutter **3.50.2** stable (Dart 3.14.2).

```bash
flutter pub get
# Generated files are committed; re-run this only after changing annotated code.
dart run build_runner build
flutter run
```

## How to trigger each state

*TODO (Phase 4): debug sheet, airplane mode, force empty.*

## Architecture

*TODO (Phase 6): text diagram.* Feature-first: `lib/features/notices/{domain,data,presentation}`
plus shared `lib/core`. Presentation never imports data.

## Key decisions

- **`material_ui` instead of `package:flutter/material.dart`.** Flutter 3.47+ moved Material
  into the `material_ui` package and deprecated the old import, so the app imports
  `package:material_ui/material_ui.dart`.
- **Localization delegates are set by hand** in `app.dart`. easy_localization 3.0.8 still hands
  out the deprecated `flutter_localizations` Material delegates, which `material_ui` widgets do
  not see, so the Bangla locale crashed with "No MaterialLocalizations found". The app uses
  easy_localization's own delegate plus `material_ui`'s `GlobalMaterialLocalizations.delegates`.
- **riverpod_lint without custom_lint.** riverpod_lint 3.x is an `analysis_server_plugin`
  enabled in `analysis_options.yaml`, so `flutter analyze` runs its rules. custom_lint is no
  longer needed: current riverpod_lint and custom_lint no longer resolve together.
- **Colour literals only in `core/theme/palette.dart`.** Widgets read `ColorScheme`,
  `AppColors` and `AppSpacing` through `context.appColors` / `context.spacing`.
- **Bangla digits** are applied to every number shown to the user (`localizeDigits`), because
  easy_localization interpolates ASCII digits.

*More in Phase 6.*

## What I cut

*TODO*

## What I'd do with more time

*TODO*

## AI usage

All prompts, in order and verbatim: [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).

## Screenshots

*TODO (Phase 6).*
