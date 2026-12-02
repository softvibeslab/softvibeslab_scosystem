# Principles

> Language: **English** · [Espanol](principles.md)

## 1. Spec Before Code

Every initiative larger than two days starts with a navigable spec: written scope, acceptance criteria, risks and RACI.

## 2. TDD For Production Code

Production code is written test-first: each behavior starts with a test that fails for the
expected reason (RED) and ends when that test passes (GREEN). The observed output of both
steps is kept as evidence. Exceptions (throwaway spike, purely visual tweak, configuration)
are declared with a reason, never silently. Rule: `rules-neutral/workflow-tdd.md`.

## 3. TRUST 5 Before Delivery

Every delivery passes through:

- Tested
- Readable
- Unified
- Secured
- Trackable

## 4. Human Approval At Checkpoints

Agents can prepare artifacts and recommendations, but they do not approve critical decisions on their own.

## 5. Decisions Are Versioned

Relevant technical decisions use an ADR. Relevant business decisions use a decision log or a business ADR.

## 6. Shared Memory

Every significant session closes with objective, files touched, decisions, open items and evidence.

## 7. Privacy By Default

Raw sources, sensitive data, credentials or logs with private data are not shared without explicit approval.

## 8. Friction Proportional To Risk

Every request takes one lane (Answer, FTD or Contract) according to its risk: silence for the
trivial, full ceremony where a failure is expensive. A process that annoys on harmless work
ends up switched off and stops protecting what matters. Rule: `rules-neutral/workflow-lanes.md`.
