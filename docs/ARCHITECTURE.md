# Architecture

Layers (dependencies point downward only; enforced by `tools/check_arch.dart` in CI):

| Layer | Path | Rule |
|---|---|---|
| UI | `lib/ui`, `lib/app.dart`, `lib/main.dart` | widgets only; reads domain models |
| Data | `lib/data` | network (OpenAlex / Europe PMC / Crossref), pack parsing, lexicon, assets. Never imports `ui` |
| Domain | `lib/domain` | pure Dart: pack models, conflict resolution, text cleaning, tokenizing, source ranking. No Flutter / `dart:io` / `dart:ui` |
| L10n | `lib/l10n` | UI strings |

Limits: no lib file over 600 lines. `flutter test` (24 tests) covers domain, data and widgets.

Known debt: `LiveEngine` is still a static-method class (no injectable interface) and `LiveScreen` owns its state.
Next step: an `EvidenceSource` interface plus a controller for the live screen.
