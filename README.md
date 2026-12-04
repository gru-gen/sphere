# Sphere

A production-like, high-load e-commerce system (an electronics store with its own payment service).

| Document | Purpose |
|---|---|
| [CONTRIBUTING.md](CONTRIBUTING.md) | how we work: layout, code and async rules, money, quality gates, review, commits, tags, documentation |
| [CHANGELOG.md](CHANGELOG.md) | what each milestone added |
| [docs/adr](docs/adr/README.md) | architecture decision records, each with a revisit trigger and a fitness function |
| [docs/fitness-functions.md](docs/fitness-functions.md) | the automated checks that keep decisions and conventions true |

## Repository layout

```
src/        services, building blocks, contracts, gateway, storefront, Aspire host
tests/      test projects (mirror of src/)
load/       k6 load-test scenarios
deploy/     Docker Compose, Helm charts, ArgoCD applications
docs/       ADRs, architecture (C4, SLOs), evidence, runbooks, postmortems
eng/        repository scripts (checks that run in CI and locally)
```

## Quality gates

Warnings are errors; the analyzer set, the banned-API list and the code style are enforced by the build
(`Directory.Build.props`, `.editorconfig`, `BannedSymbols.txt`); NuGet versions live only in `Directory.Packages.props` and
restore runs in locked mode in CI. The full table and the protocol for adding a rule are in [CONTRIBUTING.md](CONTRIBUTING.md#5-quality-gates-and-how-a-rule-is-introduced).

## Run it

```bash
dotnet run --project src/AppHost          # Aspire dashboard with every service and UI
dotnet test Sphere.slnx
eng/check-adrs.sh                         # the repository checks that CI runs
```
