# Softlab - Onboarding

> Language: **English** · [Espanol](README.md)
>
> Version: **1.0.0** · Documentation reviewed: **2026-12-02**

Welcome. This package helps teams deliver with **spec-driven development (SDD)** and AI — same process for any stack.

## Open First

1. Open `OPEN_ME_FIRST.html`
2. Select your area and IDE/copilot
3. Read [START_HERE.en.md](START_HERE.en.md) and the [documentation index](docs/README.md)
4. Generate a profile: `install/bootstrap-project.*` or copy `team-bootstrap/project-profile.local.example.yml`

## What This Package Does

```text
Input -> AI guidance -> Requirement -> Design and plan -> Validation -> Delivery
```

Specialized by layer (backend, frontend, android, ios, maui, data, infra) — **not** by vendor framework. Your framework goes in `project-profile.local.yml`.

## Main Rules

- No customer data, credentials, or database dumps; any raw-source exception must be
  explicit in `install/neutral-allowlist.txt`
- Spec before code (CP2 or ai-specs equivalent)
- TRUST 5 on every delivery

To adopt the framework in a product repository, follow
[the installation manual](docs/install-existing-project.md). In an installed copy,
governance lives under `.softlab/` while initiative records live under
`work/features/` and small changes under `ai-specs/changes/` at the product root.
Product-specific documentation never belongs in the central framework repository; see
the [isolation contract](docs/project-isolation.md).

## English On-Ramp

Functional docs are primarily Spanish; code and identifiers are English.

- `START_HERE.en.md`
- `docs/spec-driven-development.md`
- `core/principles.en.md`
- `core/feature-lifecycle.en.md`
- `core/trust5-checklist.en.md`
- `core/glossary.en.md`
