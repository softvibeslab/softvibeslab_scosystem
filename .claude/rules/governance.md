# Gobernanza Softlab (siempre activa)

- Contrato antes de codigo: iniciativa > 2 dias requiere SPEC (`templates/spec-template.md`, CP2). No inventar APIs, rutas, metricas ni datos fuera de ella.
- Decision tecnica relevante requiere ADR (`templates/adr-template.md`, skill `/adr`).
- **Todo cambio pasa por TRUST 5** (`core/trust5-checklist.md`, skill `/trust5`) antes de cerrarse: gate con evidencia ejecutada, nunca declarativo.
- Ciclo CP0-CP5 (`core/feature-lifecycle.md`) con DoR/DoD (`core/definition-of-ready-done.md`).
- Privacy by default: sin secretos, datos reales ni nombres de clientes. Excepciones solo documentadas en `install/neutral-allowlist.txt`.
- Documentacion funcional en el idioma del proyecto; codigo, commits e identificadores en ingles.
- Antes de cerrar trabajo: `install/verify-governance.*` y, si se toco el paquete, `install/verify-neutral-package.*` y `install/build-adapters.* -Check`.
