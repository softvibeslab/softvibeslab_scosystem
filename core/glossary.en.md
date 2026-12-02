# Glossary

> Language: **English** · [Espanol](glossary.md)

Shared vocabulary of the Softlab. If a term appears in specs, ADRs or dashboards, its canonical definition is here.

## Lifecycle

| Term | Definition |
|---|---|
| Softlab | Neutral, generic framework to take an initiative from input to delivery with AI guidance, gates and evidence. |
| Pattern | `input -> AI guidance -> requirement -> design and plan -> validation -> delivery`. Same across every layer. |
| CP0 Intake | Capture of context, sources, no-goals and preliminary owners. Does not authorize implementation. |
| CP1 SRS | Software Requirements Specification: problem, needs, risks, traceability and human approval. |
| CP2 SPEC | Executable specification: requirements, RACI, acceptance criteria and test plan. |
| CP3 Implementation Plan | Tasks per layer, contracts, branch strategy, gates and expected evidence. |
| CP4 Validation | Tests, security, evidence, TRUST 5 and advance decision. |
| CP5 Closure | Memory, learning, versioned decisions and next backlog. |
| Lane | Process level a request takes according to its risk: Answer, FTD or Contract (`rules-neutral/workflow-lanes.md`). |
| FTD | Fast-Track Development: lane for a change scoped to one layer with no new contract; a single `ftd.md` document. |
| Escalation | Moving from FTD to the Contract lane when an objective criterion applies (multi-layer, contract, schema, auth, dependency, ADR, > 2 days). |
| Gate | Verifiable condition that must be met to advance from one checkpoint to the next. |
| Waiver | Explicit, approved acceptance of not meeting a gate, with reason and expiry. |

## Quality And Governance

| Term | Definition |
|---|---|
| RED / GREEN | TDD evidence: observed output of the test failing for the expected reason (RED) and then passing (GREEN). |
| TDD Exception | Declared, justified case where test-first does not apply (spike, visual tweak, configuration). |
| TRUST 5 | Tested, Readable, Unified, Secured, Trackable. Applied before every delivery. |
| ADR | Architecture Decision Record. Relevant, versioned technical decision. |
| Business ADR | ADR for relevant business decisions. |
| Decision Log | Lightweight record of decisions that do not warrant a full ADR. |
| RACI | Responsible, Accountable, Consulted, Informed. Each initiative declares a single Accountable. |
| DoR / DoD | Definition of Ready / Definition of Done. See `definition-of-ready-done.md`. |
| NFR | Non-Functional Requirement (latency, availability, security, accessibility). |
| SRS | Software Requirements Specification (CP1 output). |
| Layer Pack | Specialization of the pattern for a layer: profile, quickstart, checklists and database context. |
| Shared Memory | Session close with objective, files, decisions, open items and evidence. |

## Layers

| Layer | Runtime | Direct DB access |
|---|---|---|
| android | kotlin-compose | yes (local store) |
| backend | api-services | yes (server DB) |
| frontend | web-ui | no (payload only) |
| ios | swift-swiftui | yes (local store) |
| maui | dotnet-maui | yes (local storage) |
| data | pipelines-warehouse | yes (curated data) |
| infra | iac-platform | no (config and platform) |

## Privacy

| Term | Definition |
|---|---|
| Neutral package | Package with no raw sources, data, raw SQL, credentials or customer content. |
| Anonymized schema | Data model with generic entities replacing the real ones in a private annex. |
| Privacy by default | Sensitive data, credentials or private logs are not shared without explicit approval. |
