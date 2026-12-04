# ADR-XXXX: <short title in imperative form>

- **Status:** Proposed | Accepted | Deprecated | Superseded by ADR-YYYY
- **Date:** YYYY-MM-DD
- **Deciders:** <who decided>
- **Reversibility:** one-way door | two-way door - <what reversing would cost>

## Context

What is the problem, which forces are in play (business, technical, team, cost),
what constraints exist. Numbers where they exist: the load, the data volume,
the budget, the measured value that triggered the decision.

## Decision

The decision, stated in one or two sentences. Then the essential details.

## Consequences

- Positive: ...
- Negative / risks: ...
- Follow-ups: ...

## Revisit when

A measurable trigger that re-opens the decision: a number crossed (RPS, rows,
teams, cost), a date, or an event (a dependency changes licence, a requirement
appears). "When it stops working" is not a trigger.

## Fitness functions

The test, rule, analyzer or check that keeps the decision true in the code, and
where it runs (build, CI, nightly). Registered in `docs/fitness-functions.md`.
A decision without a fitness function is a wish.

## Alternatives considered

| Alternative | Why not |
|---|---|
