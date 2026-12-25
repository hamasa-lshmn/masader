# المصادر (masader)

مش بنقول رأينا. بنوريك المصادر بتقول إيه، وتاريخها، وفين بتختلف.

An Android app for claims people argue about. It never states a verdict: it shows what the reviewed sources say, counts the positions, ranks evidence by a published rule, and shows where sources conflict. Every quote is a stored verbatim excerpt from the published abstract, checked at pack-build time; every source is checked for retraction in Crossref.

- Flutter, Android, Arabic-first with an English toggle, fully offline.
- Three reviewed questions ship inside the APK: evolution and human origins, coffee and heart disease, vitamin D supplements.
- Download: see the Releases page.

Files live at the repository root for upload convenience; the workflow places them into `lib/` and `assets/packs/` before building.

The release signing key is required for updates. Losing it means existing installs cannot be updated.
