# Examples

Ejemplos resueltos del Softlab. Son **ficticios** y **no prescriben stack**: ilustran el patron SDD CP0 -> CP5 con artefactos llenos. Algunos usan .NET, Next.js o iOS como *demostracion*; tu equipo declara su runtime en `team-bootstrap/project-profile.local.yml` y opcionalmente copia una guia de `stack-guides/`.

## Ejemplos

| Ejemplo | Capas | Que muestra |
|---|---|---|
| `feature-notification-preferences/` | backend, frontend | Recorrido completo CP0-CP5 con todos los artefactos (incluye ADR, decision log y threat model). **Referencia principal web + API.** |
| `feature-work-order-sync/` | backend, maui | CP0-CP5 en stack **backend + MAUI**: MVVM, SQLite, cola de sync, adapters Android/Windows y contrato API existente. **Referencia principal MAUI + API.** |
| `feature-shift-handover/` | backend, frontend, maui | CP0-CP5 con **las tres capas** en una iniciativa: API .NET Core, dashboard Blazor y confirmacion en MAUI. **Referencia stack completo.** |
| `feature-daily-sales-dataset/` | data | CP0-CP5 en capa de datos: contrato de dataset, reglas de calidad, linaje y ADR de granularidad. |
| `feature-staging-environment/` | infra | CP0-CP5 en capa de infra: IaC, matriz de entornos, secretos externalizados y ADR de paridad. |
| `ai-spec-api-rate-limit/` | backend (modo ai-specs) | Pipeline ai-specs resuelto: proposal, spec, design, tasks, verification-summary (ver `../ai-specs/mapping-cp0-cp5.md`). |
| `feature-offline-field-tasks/` | ios | CP0-CP5 en capa iOS: cache local, cola de sync, Keychain y trabajo offline de tareas de campo. |
| `ftd-fix-discount-rounding/` | backend (carril FTD) | Bug de una capa resuelto en el carril Fast-Track: un solo `ftd.md`, escalamiento descartado y evidencia RED -> GREEN. |
| `feature-inventory-forecast/` | backend **poliglota** (C# + Python) + frontend (Next.js) | CP0-CP5 con **un contrato unico servido por dos runtimes**; runtime asignado por endpoint en CP3 y ADR de runtime split. |

## Como Usarlo

1. Lee los artefactos en orden: `cp0` -> `cp1` -> `cp2` -> `cp3` -> `cp4` -> `cp5` (en el ejemplo ai-specs: `proposal` -> `spec` -> `design` -> `tasks` -> `verification-summary`).
2. Compara cada uno con su plantilla en `../templates/` (o `../ai-specs/changes/_template/`).
3. Usalo como referencia al iniciar tu propia iniciativa (`../install/scaffold-feature.*` o `../install/scaffold-ai-spec.*`).

> Nota: los nombres de entidades (`CUSTOMER`, `ORDER`, etc.) son genericos. En un proyecto real se reemplazan en un anexo privado, nunca dentro del paquete neutral.
