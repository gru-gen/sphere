# Changelog

All notable changes to Sphere are recorded here, one section per milestone, in the
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format. Section names are the milestone tags.

<!-- region: v0.0 -->
## [v0.0] — 2026-12-04 — Agreements, repository and workflow

### Added

- Repository layout: `src/` (Services, BuildingBlocks, Contracts, Gateway, Web), `tests/`, `load/`, `deploy/`, `docs/`, `eng/`;
  `.gitattributes` (LF in the repository), `.gitignore` (build output, IDE files, local secrets).
- Build conventions for every future project: `global.json` (SDK 10.0.100, `latestFeature`), `Directory.Build.props`
  (nullable, warnings as errors, `latest-recommended` analyzers, threading analyzers, banned APIs, NuGet audit, locked restore,
  deterministic build), `Directory.Build.targets` (settings a project cannot override: globalization on),
  `Directory.Packages.props` (Central Package Management with transitive pinning; MediatR pinned to 12.5.0).
- Quality gates: `.editorconfig` with naming rules and the named analyzer set (VSTHRD002/100/110, CA1849, CA2016, CA2012,
  CA1309/1310, CA1848; CA1307 at `suggestion`), CA2007 on for libraries and off for applications and Blazor; `BannedSymbols.txt` with a replacement
  in every message; the rule-introduction protocol (suggestion - baseline - warning).
- `CONTRIBUTING.md`: layout rules, C# conventions, the async rules (application / library / Blazor), the money representation
  (minor units + ISO 4217 currency, `checked` arithmetic, largest-remainder allocation), the gates table, review rules with
  severity prefixes, Conventional Commits, trunk-based development, milestone tags, definition of done.
- Review as a system: `.github/pull_request_template.md` with the general and the money-path checklists.
- Decisions: ADR template (MADR-lite with *Reversibility*, *Revisit when* and *Fitness functions*), ADR-0001 (record
  architecture decisions), the ADR index, `eng/check-adrs.sh` as the first fitness function, `docs/fitness-functions.md`.
- `README.md`, `src/README.md`; empty `Sphere.slnx`.
<!-- endregion -->
