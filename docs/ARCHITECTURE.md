# Masader Architecture

## Layer Overview

Dependencies flow strictly downward and are enforced in CI by [`tools/check_arch.dart`](../tools/check_arch.dart) (max 500 lines per file under `lib/`).

```mermaid
flowchart TD
  UI["lib/ui + lib/app.dart (Flutter Widgets + Riverpod Consumers)"]
  APP["lib/application (Riverpod Providers & Notifiers)"]
  DATA["lib/data (HTTP Clients, Asset Loaders, Parsers)"]
  DOMAIN["lib/domain (Pure Dart Models, Pipeline, Interfaces)"]
  UI --> APP
  UI --> DOMAIN
  APP --> DOMAIN
  APP --> DATA
  DATA --> DOMAIN
```

| Layer | Path | Responsibilities | Forbidden Imports |
|---|---|---|---|
| **Domain** | `lib/domain/` | Pure Dart models (`Pack`, `LiveSource`, `LiveResult`, `Translation`), conflict resolution, text cleaning, BM25F ranking, pure live evidence pipeline, repository interfaces (`EvidenceSource`, `PackRepository`, `LexiconRepository`), domain exceptions. | `package:flutter`, `flutter_riverpod`, `dart:io`, `dart:ui`, `data/`, `application/`, `ui/` |
| **Data** | `lib/data/` | `RemoteEvidenceSource` (Europe PMC, OpenAlex, Crossref), `AssetPackRepository`, `AssetLexiconRepository`, JSON pack parser. | `application/`, `ui/` |
| **Application** | `lib/application/` | Riverpod providers (`providers.dart`) and state notifiers (`LiveController`, `ArabicLocaleNotifier`). | `ui/`, `flutter/material.dart`, `dart:io` |
| **UI** | `lib/ui/`, `lib/app.dart` | Stateless / Consumer widgets rendering state from `application` and `domain`. | `data/`, `dart:io` |
| **L10n / Theme** | `lib/l10n/`, `lib/theme.dart` | Editorial theme constants and bilingual strings. | — |

## Architecture Decision Records (ADRs)

### ADR-01: Pure-Dart Evidence Pipeline in Domain
- **Context:** Previously `live.dart` mixed HTTP transport (`dart:io`), Crossref inspection, quote selection, BM25F ranking, and Flutter widgets in one 1,881-line file.
- **Decision:** Move `processLiveCandidates`, `pickQuote`, `classifyReview`, `inspectCrossrefMessage`, `normalizeDoi`, and `escapeEuropePmcQuery` into `lib/domain/live_pipeline.dart`, keeping `lib/data/live_engine.dart` focused solely on HTTP transport and JSON response decoding.
- **Consequence:** All ranking, deduplication, retraction filtering, and quote verification logic runs deterministically in pure Dart unit tests without mocks or network calls.

### ADR-02: Injectable Repository Interfaces + Riverpod
- **Context:** `LiveScreen` and `MasaderApp` previously called `LiveEngine.search`, `Lexicon.load`, and `rootBundle` directly inside `StatefulWidget` state.
- **Decision:** Introduce `EvidenceSource`, `PackRepository`, and `LexiconRepository` in `lib/domain/repositories.dart` and wire them through Riverpod 3 providers in `lib/application/providers.dart`.
- **Consequence:** Controllers (`LiveController`) and providers (`packsProvider`) are tested in isolation with `ProviderContainer` and in-memory fakes (`test/architecture_test.dart`).

### ADR-03: Automated Architecture Gate
- **Context:** Without automated guardrails, God-files and layer leaks return over time.
- **Decision:** Run `dart tools/check_arch.dart` in GitHub Actions on every push and PR, failing on files > 500 lines or layer boundary violations.
