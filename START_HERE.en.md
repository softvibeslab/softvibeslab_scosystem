# START HERE - Softlab Neutral Core

> Language: **English** · [Espanol](START_HERE.md)
>
> Version: **1.0.0** · Reviewed: **2026-12-02**

Stack-**agnostic** package for **spec-driven development (SDD)** with AI: same CP0-CP5 rules for Next.js, Android, MAUI, .NET, Python, or any runtime you declare in your profile.

## Open First

```text
OPEN_ME_FIRST.html
```

Terminal: `./install/open-onboarding.sh` (macOS/Linux) or `pwsh -File ./install/open-onboarding.ps1` (PowerShell 7).

> Looking for a specific manual? Open **`docs/README.md`**.
>
> Using it with another project? Install it first. Product-specific documentation must
> remain in that repository; see **`docs/project-isolation.md`**.

## Recommended Order

1. Open `OPEN_ME_FIRST.html` (area + IDE).
2. Read `docs/spec-driven-development.md` — **what SDD means here**.
3. Read `README_NEUTRAL_PACKAGE.md`.
4. Verify: `install/verify-neutral-package.*`
5. Understand CP0-CP5: `core/feature-lifecycle.en.md`
6. **Declare your stack** (not the package default):
   - Copy `team-bootstrap/project-profile.local.example.yml` (agnostic) to `project-profile.local.yml`
   - Set `active_layers`, `runtime.<layer>`, and `verification` (your build/test commands)
   - Or wizard: `install/bootstrap-project.* --runtime backend=your-stack`
   - Optional stack examples: `.example.dotnet.yml`, `.example.polyglot.yml`
7. Validate profile: `install/verify-governance.* --profile team-bootstrap/project-profile.local.yml`
8. Pick a layer: `layer-packs/<layer>/QUICKSTART.md`
9. Create work: `install/scaffold-feature.*` (feature) or `install/scaffold-ai-spec.*` (small change). See `docs/cp0-cp5-vs-ai-specs.md`
10. Pattern examples (fictional): `examples/README.md`
11. Optional stack guides: `examples/stack-guides/`
12. Existing repo: `docs/install-existing-project.md` + `install/install-into-project.*`

## Framework vs Your Stack

| Package defines | Your team defines |
|---|---|
| CP0-CP5, templates, TRUST 5 | `runtime.backend`, `runtime.frontend`, … |
| Generic layer pack (`api-services`) | `dotnet-core`, `node`, `fastapi`, `nextjs`, … |
| Expected gates | `verification.build_cmd`, `test_cmd`, … |

## Tools

| Tool | Purpose |
|---|---|
| `bootstrap-project.*` | Generate local profile |
| `scaffold-feature.*` | New SDD feature in the product's `work/features/` |
| `scaffold-ai-spec.*` | Small change in the product's `ai-specs/changes/` |
| `run-quality-gates.*` | Run profile build/test/lint commands |
| `verify-openapi.*` | OpenAPI vs CP2 spec (CP4) |

## Verification

- `verify-neutral-package.*` — neutrality
- `verify-governance.*` — methodology (no specific stack required)
