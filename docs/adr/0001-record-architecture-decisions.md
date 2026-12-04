# ADR-0001: Record architecture decisions

- **Status:** Accepted
- **Date:** 2026-12-04
- **Deciders:** Sphere author
- **Reversibility:** two-way door - stopping costs nothing; the price of never having
  started is paid later, in re-opened decisions.

## Context

Sphere is built over many months. Every step makes decisions that
are hard to reverse: database engines, message brokers, consistency models, the
representation of money, deployment topology. Without a written record, the reasons
behind a decision are lost, later steps re-open settled questions, and reviewers
cannot tell a deliberate trade-off from an accident. A record that only describes the
decision has a second failure mode: it stays "accepted" long after the context that
justified it has changed, and nothing in the code base notices when the decision is
quietly violated.

## Decision

Every architecturally significant decision is recorded as an ADR in `docs/adr/`,
using the MADR-lite template in `0000-template.md`. A decision is significant when it
is expensive to reverse, affects more than one service, or costs money or time. Each
ADR states its reversibility (one-way or two-way door), a *Revisit when* trigger that
is measurable, and the *Fitness functions* that keep the decision true in the code.
ADRs are immutable once accepted; a change is a new ADR that supersedes the old one.
The index in `docs/adr/README.md` lists every ADR with its status; every
fitness function is registered in `docs/fitness-functions.md`.

## Consequences

- Positive: decisions have context, alternatives and a trigger for review; onboarding
  reads the index instead of asking people; a violated decision fails a build or a
  test instead of surfacing in an incident.
- Negative / risks: writing takes time; a stale status misleads; a fitness function
  that is too narrow gives false confidence.
- Follow-ups: the first set of system-level ADRs is written by the next steps,
  each with its trigger and its check.

## Revisit when

- An ADR is superseded twice within a year - the template is not capturing what
  actually changes.
- Two consecutive steps add no fitness function for a new ADR - the section has
  become a formality and the rule needs teeth (or the decisions were not significant).
- The project gets a second team: the index then needs ownership and a review cadence
  of its own.

## Fitness functions

- `eng/check-adrs.sh` (CI): every ADR has the required header
  fields with valid values and the required sections including *Revisit when* and
  *Fitness functions*; numbers are unique; the index lists every file and every index
  row points to an existing file.

## Alternatives considered

| Alternative | Why not |
|---|---|
| Wiki pages | drift away from the code; no review flow; not versioned with the code |
| ADRs without revisit triggers and fitness functions | the usual format, and the reason most ADR folders become a graveyard of decisions nobody checks against the code |
| No records | the default, and the reason most systems cannot explain themselves after a year |
