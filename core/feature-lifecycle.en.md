# Feature Lifecycle CP0-CP5

> Language: **English** · [Espanol](feature-lifecycle.md)

## Lanes

Before the lifecycle, every request takes one lane (`rules-neutral/workflow-lanes.md`, guide
`docs/work-lanes.md`):

| Lane | When | Artifact |
|---|---|---|
| Answer | Explain, compare, audit, review | None (read-only) |
| FTD | Change scoped to one layer with no new contract (small story, bug, tweak) | Single `ftd.md` |
| Contract | Any escalation criterion: multi-layer, contract, schema, auth/sensitive data, dependency, ADR, > 2 days | CP0-CP5 (this document) or ai-specs |

## Flow

```text
CP0 Intake
-> CP1 SRS
-> CP2 SPEC
-> CP3 Implementation Plan
-> CP4 Validation
-> CP5 Closure
```

## CP0 Intake

Input from ticket, conversation, files, meeting or dashboard.

Output:

- context
- sources
- open questions
- no-goals
- preliminary owners

Template: `../templates/intake-template.md`.

## CP1 SRS

Turns context into problem, users, needs, risks and traceability.

Output:

- problems
- needs
- vision
- traceability matrix
- human approval

Template: `../templates/srs-template.md`.

## CP2 SPEC

Turns the SRS into an executable specification.

Output:

- functional requirements
- non-functional requirements
- RACI
- verifiable acceptance criteria, each linked to a named test
- test plan
- initial tasks

Template: `../templates/spec-template.md`.

## CP3 Implementation Plan

Plans implementation by layer.

Output:

- tasks per team, in test -> implementation pairs (`Txx-test` RED, `Txx-impl` GREEN)
- contracts
- branch strategy
- expected evidence
- gates

Template: `../templates/implementation-plan-template.md`.

## CP4 Validation

Validates tests, security, evidence and TRUST 5. Between CP3 and CP4, implementation runs
the pairs in order: RED, GREEN, refactor.

Output:

- test results
- TDD evidence: observed RED and GREEN rows per pair (`--strict` verifies it)
- findings
- waivers if any
- advance decision

Template: `../templates/validation-report-template.md`.

## CP5 Closure

Closes with memory, learning, final dashboard and next backlog.

Template: `../templates/closure-template.md`.
