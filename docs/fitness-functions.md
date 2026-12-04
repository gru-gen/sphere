# Fitness functions

An architectural fitness function is an automated check that keeps a decision or a convention true after the people who made it
have moved on. Every ADR names its fitness functions; every convention that a tool can check has one. This registry lists them all,
so that a reader can answer "what protects this?" for any decision without reading the pipeline.

Kinds of check: **build** (analyzer, MSBuild property, banned API - fails `dotnet build`), **test** (an xUnit test, including
ArchUnitNET rules - fails `dotnet test`), **script** (a repository script in `eng/`--fails CI), **admission** (a cluster policy -
rejects a deployment).

| ID | Keeps true | Decided in | Mechanism | Kind |
|---|---|---|---|---|
| FF-001 | Every ADR has the required fields and sections (including *Revisit when* and *Fitness functions*); the index and the files agree | ADR-0001 | `eng/check-adrs.sh` | script |
| FF-002 | No warning survives a build | CONTRIBUTING | `TreatWarningsAsErrors` in `Directory.Build.props` | build |
| FF-003 | The async rules that an analyzer can see hold everywhere: no blocking on tasks, no `async void`, no lost task, no forgotten token, one await per `ValueTask` | CONTRIBUTING | VSTHRD002/100/110, CA1849, CA2016, CA2012 in `.editorconfig`; CA2007 in `src/BuildingBlocks/.editorconfig` | build |
| FF-004 | Time, ids, delays, regular expressions, randomness and JSON go through the agreed APIs | CONTRIBUTING  | `BannedSymbols.txt` + `Microsoft.CodeAnalysis.BannedApiAnalyzers` | build |
| FF-005 | Identifier and protocol strings are compared ordinally | CONTRIBUTING | CA1309, CA1310 in `.editorconfig` (CA1307 at `suggestion`) | build, test |
| FF-006 | Every NuGet version is declared once, and the dependency graph cannot change without a reviewed diff | CONTRIBUTING | Central Package Management with transitive pinning; `packages.lock.json` + `--locked-mode` restore in CI | build, script |
| FF-007 | No package with a known high or critical vulnerability is restored | CONTRIBUTING | `NuGetAudit` (mode `all`, level `high`) with NU1903 and NU1904 as errors | build |
| FF-008 | Logs are structured and cost nothing when their level is off | CONTRIBUTING | CA1848 in `.editorconfig` | build |

Adding a row: when add an ADR or a convention, it adds the check here in the same pull request. A row whose mechanism
is "review" is not a fitness function; it is a reminder to build one.
