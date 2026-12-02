---
name: qa-validate
description: "Orquesta la validacion QA (CP4 o cierre de FTD) - elige modo de ejecucion en vivo o solo evidencia, organiza la evidencia por caso de prueba, genera un dashboard QA HTML autocontenido y decide el cierre (closed, closed_with_waiver o blocked) con reglas explicitas. Usar cuando una implementacion esta lista para QA o revision de stakeholders."
---

# Validacion QA Y Cierre

Valida contra el plan de pruebas y deja la decision de avance trazable. Plantilla de
salida: `templates/validation-report-template.md` (`cp4-validation.md`) o la seccion de
evidencia del `ftd.md`.

## Entradas

Feature o FTD, plan de pruebas (`/test-plan`), modo de validacion, rutas de evidencia y
estado de aprobacion.

## Pasos

1. **Elige el modo** y declaralo:
   - `live-run`: se ejecutan las pruebas o se asiste la ejecucion (suite, emulador,
     navegador, entorno de QA) y se captura evidencia nueva.
   - `evidence-only`: solo se consolida evidencia aportada o ya versionada; no se ejecuta
     nada. Nunca bloquees el flujo si el usuario eligio este modo.
   - `uat`: prueba de usuario. El PO (o quien el designe) ejecuta los escenarios `UAT manual`
     aceptados en la historia con sus datos DS-xx; registra por escenario resultado,
     fecha, quien ejecuto y la aceptacion o el defecto. La aceptacion UAT se cita igual que
     la aprobacion de la historia.
2. **Empaqueta la evidencia** en `work/features/<carpeta>/evidence/`: capturas, logs,
   salidas de comandos, respuestas de API o notas manuales. Cada archivo se mapea a uno o
   mas TC con fecha, ejecutor, entorno, resultado y nota corta. Lo incompleto queda
   `PENDING`, nunca `PASS`. Anonimiza antes de guardar.
3. **Registra resultados** en el reporte: tabla de suites, evidencia TDD RED -> GREEN y
   hallazgos por severidad. Hallazgos high/med pasan por el agente `finding-verifier`
   antes de bloquear.
4. **Genera el dashboard** `work/features/<carpeta>/qa-dashboard.html`: un solo archivo HTML
   sin servidor ni dependencias externas, legible en escritorio y movil, con resumen
   PASS/PENDING/FAIL, matriz de casos con enlaces a evidencia, miniaturas de imagen
   ampliables, extractos de texto/JSON y panel de cierre. Los casos pendientes nunca se
   ocultan.
5. **Decide el cierre** con estas reglas, en orden:
   1. Regresion bloqueante confirmada -> `blocked`.
   2. Flujos criticos sin verificar y sin waiver aprobado -> `blocked`.
   3. Flujo principal validado y huecos no criticos -> `closed_with_waiver` (cada pendiente
      nombrado en la tabla de waivers con responsable y vencimiento).
   4. Flujo principal y checks tecnicos completos -> `closed`.
6. **Cierra el gate**: TRUST 5 (`/trust5`) y
   `install/verify-governance.* <raiz> --feature <carpeta> --strict`. Escribe la decision,
   quien decide y el siguiente paso real.

## Reglas

- No inventes PASS a partir de evidencia vaga; no cierres por presion de calendario.
- No sobrescribas evidencia de otras features.
- Todo queda en archivos del repo; el chat no es evidencia.
