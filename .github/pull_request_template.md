## Intent

_One paragraph: what changes, why, and what breaks for a customer or an operator if this change is wrong._

**Kind of change:** feature | fix | refactor | migration | contract | infrastructure | docs

**Touches the money path** (computes, stores or transmits an amount): yes | no - if yes, fill in the money checklist below.

## Checklist

- [ ] **Intent** - the paragraph above says what breaks if this is wrong; the title is a Conventional Commit.
- [ ] **Correctness** - the tests describe the behaviour, not the implementation; the failure cases are tested, not only the happy path.
- [ ] **Idempotency and retries** - every call that may be retried (HTTP, message handler, job) is safe to run twice; the retry has a budget.
- [ ] **Failure handling** - timeouts and cancellation are passed through; a dependency failure degrades, it does not cascade.
- [ ] **Migrations** - schema changes are SQL files run by the migration job, start with `lock_timeout`, and are backward compatible with the running version.
- [ ] **Contracts** - a changed `.proto` or event schema is additive, or the breaking change is versioned and announced.
- [ ] **Security** - no secret in the diff; new endpoints have an authorization policy; no PII in logs or metrics.
- [ ] **Performance** - the query count and the allocation profile of the hot path are known; a new cache has an owner, a TTL and an invalidation rule.
- [ ] **Operability** - a new alert comes with a runbook; a new config value has a default and a validation on start.
- [ ] **Documents** - README of the service, ADR (with *Revisit when* and *Fitness functions*), `CHANGELOG.md`.

## Money checklist (only for a change on the money path)

- [ ] Amounts are `Money` (minor units + currency) end to end: no `decimal`, `double` or `float` holds an amount, in code, in a contract or in a column.
- [ ] Every rounding happens once, with the rounding mode written next to the operation and covered by a test.
- [ ] Splits go through `Money.Allocate`; a test asserts that the parts sum to the whole.
- [ ] Arithmetic is `checked`; a test proves that an overflow throws.
- [ ] Every operation that charges, refunds or moves money carries an idempotency key, and the second call with the same key is tested.
- [ ] The ledger entries balance (debits = credits) in a test; nothing updates or deletes a ledger row.
- [ ] A state that cannot be known (`Unknown` after a timeout) is represented and reconciled, not guessed.
- [ ] PCI scope is unchanged, or the ADR that moves the boundary is in this pull request.

## For the reviewer

Comment prefixes: `blocking:` must change before merge (say why) . `nit:` the author decides . `question:` needs an answer, not necessarily a change.
Read the tests first, then the migration and the contract, then the code. Nothing the pipeline checks deserves a comment.