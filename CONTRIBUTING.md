# Contributing to Sphere

This document is the rulebook of the repository: how the code is organized, written, checked, reviewed, committed and
documented. Decisions about the architecture itself are in `docs/adr/`. A rule that a tool can check is wired into the
build; this document explains the rules and holds the ones no tool can check.

## 1. Repository layout

```
src/Services/<Name>/                one folder per microservice
src/BuildingBlocks/                 shared infrastructure code only (no domain types)
src/Contracts/                      .proto files and JSON event schemas
src/Gateway/                        YARP gateway + BFF
src/Web/                            Blazor storefront
src/AppHost/, src/ServiceDefaults/  Aspire orchestration and the service chassis
tests/                              test projects, mirroring src/
load/                               k6 scenarios
deploy/                             infrastructure as code
docs/                               documentation as code
eng/                                repository scripts: checks that run in CI and locally
```

<!-- region: layout-rules -->
Two rules keep the layout honest:

- **One owner.** Every folder belongs to exactly one service or to the platform (BuildingBlocks, deploy, docs).
  A service never references another service's project; services share only `src/Contracts`.
- **No domain types in BuildingBlocks.** Shared code is infrastructure: messaging with outbox, telemetry defaults, web defaults.
  The moment `Product` or `Order` appears in a shared library, every service is coupled to it — the shared-kernel trap.
<!-- endregion -->

## 2. .NET and C#

<!-- region: csharp -->
- .NET 10 LTS, `LangVersion latest`, `Nullable` and `ImplicitUsings` enabled; `TreatWarningsAsErrors`; analyzers `latest-recommended`
  plus the rules enabled one by one in `.editorconfig` (each with its reason); `EnforceCodeStyleInBuild`.
  All of this is set once in `Directory.Build.props` (defaults a project may override) and `Directory.Build.targets`.
- Central Package Management (`Directory.Packages.props`) is the only place where a NuGet version appears.
  Versions are pinned;
  `packages.lock.json` files are committed; CI restores with `--locked-mode`.
- Project naming: `Sphere.<Service>.Api`; `Sphere.<Service>.Domain|Application|Infrastructure` only where Clean Architecture is used
  (Ordering, Inventory, Payment); `Sphere.BuildingBlocks.<Topic>`; `Sphere.Contracts.<Area>`;
  tests `Sphere.<Service>.Tests.Unit` and `Sphere.<Service>.Tests.Integration`.
- Namespaces follow folders. File-scoped namespaces. One public type per file (small records may share a file with their owner).
- `sealed` by default; `internal` by default inside a service; `record` for messages, DTOs and value objects.
- Vertical slices: one use case = one folder `Features/<Area>/<UseCase>/` with the request, validator, handler and endpoint.
- Time comes from `TimeProvider`; ids are `Guid.CreateVersion7()`; money is `Money`. `DateTime.Now`, `Guid.NewGuid()`,
  `Thread.Sleep` and the other entries of `BannedSymbols.txt` do not compile.
- Strings that are keys, identifiers or protocol values are compared with `StringComparison.Ordinal`; user-visible text goes through
  the current culture explicitly. The test suite runs once under `tr-TR` to catch the difference.
- Logging through `ILogger<T>` with `LoggerMessage` source generators; structured properties, never string interpolation; no PII in logs.
- Errors to clients are RFC 9457 Problem Details; exceptions are for invariant violations and infrastructure failures, not for control flow.
- Tests: xUnit v3; names read as sentences, e.g. `Creates_product_when_data_is_valid`; integration tests use Testcontainers.
<!-- endregion -->

## 3. Async rules

<!-- region: async -->
The three async bugs that take a service down are blocking on a task, an unobserved task and an `async void` method. The
analyzers (VSTHRD002, VSTHRD110, VSTHRD100) refuse to compile them; the rules below cover what an analyzer cannot see.

**Everywhere**

- `async` all the way: a method that awaits returns `Task`/`Task<T>` (or `ValueTask` only when a measured hot path proves the need),
  never blocks with `.Result`, `.Wait()` or `GetAwaiter().GetResult()`, and never returns `void`.
- `CancellationToken ct` is the last parameter of every async method and is passed to every call that accepts one (CA2016).
  A request's token comes from the framework; a background job's token comes from its host; a token is never created from nothing
  inside a method that already has one.
- A `Task` is awaited where it is created or stored in a field with a documented owner. "Fire and forget" is a hosted service with
  a bounded channel, a shutdown budget and a logged failure, never a dangling call.
- A `ValueTask` is awaited exactly once, immediately, and never stored (CA2012).
- No `Task.Run` in a request path: the request is already on a thread-pool thread, and a second one only doubles the pool pressure.
  CPU-bound work that really needs a separate thread is measured first and lives in a hosted service.
- Timers are `PeriodicTimer` driven by `TimeProvider`; delays are `Task.Delay(…, ct)`; sleeping is banned.
- Resources that hold a connection are `IAsyncDisposable` and released with `await using`.

**Application code** (services, gateway, hosted services) — no `ConfigureAwait`: ASP.NET Core has no synchronization context,
and the call only hides the one case where it matters.

**Library code** (`src/BuildingBlocks`) — `ConfigureAwait(false)` on every await (CA2007 is on there): a library is called from
code that may own a synchronization context — a test runner, Blazor's renderer — and must not capture it.

**Blazor components** (`src/Web`) — stay on the renderer's context: no `ConfigureAwait(false)`; work that arrives from outside
(an event, a timer, a SignalR message) reaches the component through `InvokeAsync`.
<!-- endregion -->

## 4. Money

<!-- region: money -->
- Money is `Money(long MinorUnits, Currency)`: an integer count of the smallest unit of a currency (cents, kopecks, yen) and an
  ISO 4217 currency with its scale (`USD` 2, `JPY` 0, `KWD` 3). The scale lives in `Currency`, never in the number.
- The same representation in every contract and store: Protobuf `int64` + currency string, JSON number + currency string,
  PostgreSQL `bigint` + `char(3)`. Money is never serialized as a decimal string and never as a floating-point number.
- `decimal` is allowed only for rates and percentages (tax rates, discount percentages, exchange rates). Multiplying money by a
  rate produces a `decimal` that is rounded back into minor units exactly once, with a rounding mode written next to the operation
  and covered by a test. `double` and `float` never touch money.
- Splitting an amount (instalments, tax per line, a discount across lines) goes through `Money.Allocate`, which distributes the
  remainder by the largest-remainder rule so that the parts always add up to the whole.
- Arithmetic across currencies does not exist: adding `USD` to `EUR` throws. Conversion is an explicit operation with a rate,
  a timestamp and a source.
- Projects that compute money (Pricing, Basket, Ordering, Payment) compile with `CheckForOverflowUnderflow=true`: an overflow is
  an exception, never a silent wrap-around.
- A money-path change (anything that computes, stores or transmits an amount) fills in the money checklist of the pull request
  template. The implementation of `Money` arrives later; the rules apply from the first line that mentions a price.
<!-- endregion -->

## 5. Quality gates and how a rule is introduced

<!-- region: gates -->
Every rule that a tool can check is checked by the tool, not by a reviewer.

| Gate | Where it is configured | When it runs | What it catches |
|---|---|---|---|
| Warnings are errors | `Directory.Build.props` | every build | a warning nobody reads becomes a build break somebody fixes |
| `latest-recommended` analyzers + the named rules | `Directory.Build.props`, `.editorconfig` | every build | blocking on tasks, async void, lost tasks, forgotten tokens, culture-sensitive string code, string-formatting logs |
| Banned APIs | `BannedSymbols.txt` | every build | `DateTime.Now`, `Guid.NewGuid`, `Thread.Sleep`, `new Regex`, `new Random`, Newtonsoft — each with its replacement in the message |
| Code style in build | `.editorconfig` (`EnforceCodeStyleInBuild`) | every build | naming and style rules that would otherwise live only in the IDE |
| `dotnet format --verify-no-changes` | CI | every pull request | formatting drift; reviewers never comment on whitespace |
| Locked restore | `packages.lock.json`, `--locked-mode` | CI restore | a dependency graph that changed without a reviewed diff |
| NuGet audit | `Directory.Build.props` (`NuGetAudit`) | every restore | packages with known high or critical vulnerabilities, transitive ones included |
| Diff coverage ≥ 85 % on new code | CI | every pull request | a change that ships without tests for the lines it added |
| `tr-TR` test run | CI | every pull request | culture-dependent string handling that passes on an English machine |
| ADR structure | `eng/check-adrs.sh` | CI and before a tag | an ADR without a revisit trigger or a fitness function; an index that disagrees with the files |
<!-- endregion -->

<!-- region: rule-protocol -->
A new rule is introduced in three steps, never in one:

1. **Suggestion.** The rule is enabled at `suggestion` severity in a pull request that changes no code. The build stays green;
   the IDE and `dotnet format --verify-no-changes --severity suggestion` report every existing hit. The pull request states the
   production failure the rule prevents and the number of hits.
2. **Baseline.** Existing hits are either fixed or suppressed one by one with a reason (`#pragma warning disable` with a comment,
   or a folder `.editorconfig` for a whole legacy area). A blanket `NoWarn` is never a baseline.
3. **Warning.** The severity becomes `warning`, which the build treats as an error. The rule is added to the table above with the
   failure it catches. Removing a rule follows the same path in reverse and needs the same justification.
<!-- endregion -->

## 6. Commits, branches, tags

<!-- region: commits -->
- Conventional Commits: `type(scope): subject`. Types: `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`, `ci`, `chore`.
  Scope is a service or an area: `catalog`, `ordering`, `gateway`, `deploy`, `repo`.
  Examples: `feat(catalog): add keyset pagination`, `fix(ordering): release stock when payment times out`, `build(repo): pin MediatR 12.5.0`.
- Trunk-based development: one long-lived branch `main`. With a team: short-lived branches, pull requests, required checks, merge daily.
  Unfinished work is hidden behind feature flags, never parked in long branches.
- Milestone tags: each completed milestone is an annotated tag `vN.N` — a snapshot of the whole system.
  Service version tags (SemVer, image tags) arrive together with CI/CD.
- `CHANGELOG.md`: one section per milestone, Keep a Changelog format.
<!-- endregion -->

## 7. Review

<!-- region: review -->
- Every change to `main` goes through a pull request with the template in `.github/pull_request_template.md`. The template asks
  for the intent (what breaks if the change is wrong), the kind of change, and the checklist that matches it; a change on the
  money path fills in the money checklist.
- A reviewer never comments on what the pipeline checks: formatting, naming, banned APIs, analyzer rules. If a reviewer notices such
  a thing, the fix is a new gate, not a comment.
- Review comments carry a severity prefix: `blocking:` — must change before merge, with the reason; `nit:` — the author decides;
  `question:` — needs an answer, not necessarily a change. A comment without a prefix is a `nit:`.
- Review order: the tests first (what the change claims), then the migration and the contract (what cannot be rolled back),
  then the code. A pull request above 400 changed lines is split before it is reviewed.
- Service level: first response within one working day; a `blocking:` comment is answered by a change or an argument, never by silence.
- The checklists grow with the system: a mistake found in review or in an incident adds a line to the template, a rule to the
  build, or a test — in that order of preference, the automatic one first.
<!-- endregion -->

## 8. Decisions and documentation

<!-- region: docs -->
- Architecturally significant decisions are ADRs in `docs/adr/` (MADR-lite template `0000-template.md`, index in `README.md`).
  A decision is significant when it is expensive to reverse, affects more than one service, or costs money or time.
  Accepted ADRs are immutable; a change is a new ADR that supersedes the old one.
- Every ADR names its *Revisit when* — a measurable trigger (a number, a date, an event) at which the decision is re-opened —
  and its *Fitness functions* — the test, rule or check that keeps the decision true in the code. A decision without a fitness
  function is a wish; `eng/check-adrs.sh` refuses an ADR without these sections.
- `docs/fitness-functions.md` is the registry of every automated check that protects a decision or a convention: what it keeps
  true, where it runs, since which chapter.
- Diagrams are text: Structurizr DSL for C4, Graphviz DOT or Mermaid for the rest. Rendered images are build artifacts.
- Every service gets a `README.md` (purpose, API, events, how to run, how to test) and, once in operation, runbooks in `docs/runbooks/`:
  one per alert.
<!-- endregion -->

## 9. Definition of done for a change

<!-- region: definition-of-done -->
1. Builds with zero warnings (`TreatWarningsAsErrors` makes this automatic), from a locked restore, with `dotnet format` clean.
2. Tests added or updated; all green locally, including the `tr-TR` run where strings are involved.
3. Documents updated: README of the service, ADR if a decision was made (with its revisit trigger and fitness function),
   `CHANGELOG.md`.
4. Pull request template filled in; the money checklist where the change touches an amount.
5. Commit message follows section 6.
<!-- endregion -->
