---
name: trust5
description: Corre el gate TRUST 5 sobre el cambio actual - checklist, gates de codigo y verificacion de gobernanza. Usar antes de cerrar cualquier cambio o feature.
context: fork
---

# TRUST 5 Gate

Todo cambio pasa por TRUST 5 (Tested, Readable, Unified, Secured, Trackable) antes de cerrarse.

## Pasos

1. Recorre `core/trust5-checklist.md` punto por punto contra el cambio actual; reporta cada item como pasa / falla / no aplica, con evidencia. *Tested* exige evidencia RED -> GREEN por par (`ftd.md` o `cp4-validation.md`) o una `Excepcion TDD` declarada.
2. Corre los gates de codigo del stack del equipo: `install/run-quality-gates.*` (usa `verification:` del perfil local: `build_cmd`, `test_cmd`, `lint_cmd`).
3. Corre `install/verify-governance.*` (con `--feature <carpeta> --strict` si hay feature o FTD) y `install/verify-neutral-package.*` si se toco el paquete.
4. **Hallazgos**: junta los duplicados (mismo defecto en distintas palabras) y manda cada hallazgo high/med al agente `finding-verifier`, que parte de que es falso. Bloquea solo lo reproducido o trazado; lista los refutados con su razon (p. ej. "9 reportados -> 5 unicos -> 2 confirmados").
5. Si algo falla: repara o documenta el riesgo con dueno y fecha; no declares el gate pasado.
6. Cierra con veredicto claro: PASA / NO PASA, pendientes y evidencia (salida de comandos, no suposiciones).

## Reglas

- No marques items como pasados sin evidencia ejecutada.
- DoD: `core/definition-of-ready-done.md`.
