# Architecture Decision Records

Format: MADR-lite (see `0000-template.md`) with three additions: *Reversibility* (one-way or two-way door), *Revisit when*
(a measurable trigger) and *Fitness functions* (the check that keeps the decision true, registered in `../fitness-functions.md`).
Numbering: four digits, never reused. Statuses: Proposed - Accepted - Deprecated / Superseded by ADR-XXXX.
`eng/check-adrs.sh` verifies the structure of every file and the completeness of this index.

| ADR | Title | Status |
|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted |
