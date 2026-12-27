# المصادر (masader)

مش بنقول رأينا. بنوريك المصادر بتقول إيه، وتاريخها، وفين بتختلف.

An Android claim-comparison reader built with Flutter (v0.8.0). It never states a verdict: it shows what sources say, counts positions per source and per quote, ranks evidence by a published rubric, and highlights cross-study conflicts without generating summaries.

## Modes

- **Reviewed (`مراجَع`) — Offline**: Three curated packs ship inside the APK (`evolution`, `coffee`, `vitamind`), with verbatim excerpts from published abstracts, Arabic translations clearly marked below the original English, evidence-gap notes, institutional references (kept separate from evidence counts), and Crossref retraction checks.
- **Live Search (`بحث مباشر`) — Online**: Queries **Europe PMC** and **OpenAlex** directly, ranks merged candidates with BM25F (weighting titles and raising reviews within a 10% relevance band), verifies DOIs and retractions/expressions of concern in **Crossref**, and translates Arabic queries through an editable on-device Arabic–English scientific glossary (`assets/lexicon_ar_en.json`). Live results carry no stance labels and no generated summaries.

## Features

- Arabic-first (colloquial Egyptian Arabic voice) with a full English toggle and proper RTL/LTR bidirectional rendering.
- One-tap Copy DOI / URL and Open Source link actions on reviewed, institutional, and live cards.
- Transparent ranking rubric (`design_rank` 6→0, publication year, citation count) and honest evidence-gap reporting.

## Repository Layout

```text
lib/
  main.dart              # App shell, Reviewed mode UI, pack parser, conflict resolver
  live.dart              # Live search engine (Europe PMC, OpenAlex, Crossref), BM25F, Arabic Lexicon, Live UI
  theme.dart             # Shared palette, Arabic numerals, clipboard & URL actions
assets/
  packs/                 # Curated offline packs (coffee.json, evolution.json, vitamind.json)
  lexicon_ar_en.json     # Offline Arabic-to-English scientific glossary
android_icon/            # Adaptive, round, and legacy Android launcher icons
test/
  masader_test.dart      # Unit, pack-integrity, and widget test suite
.github/workflows/
  build.yml              # CI analyze/test checks + signed arm64-v8a & armeabi-v7a APK releases
```

## Development & Testing

OFL Arabic fonts (`IBM Plex Sans Arabic` and `Aref Ruqaa`) are fetched during CI into `assets/fonts/` (ignored by git). For local runs on a fresh clone, download them once as shown in `.github/workflows/build.yml`, then run:

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

Optional compile-time defines for Live Search APIs:

```bash
flutter build apk --release \
  --dart-define=OPENALEX_API_KEY=your_key \
  --dart-define=CONTACT_EMAIL=you@example.com
```

## Release Signing

The release signing key is required for in-place updates on Android (`arm64-v8a` and `armeabi-v7a` APKs are published to GitHub Releases from `main`). Losing the keystore means existing installs cannot be updated.
