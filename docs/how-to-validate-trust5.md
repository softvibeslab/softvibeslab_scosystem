# Cómo validar TRUST 5

> Revisión: 2026-12-02 · Softlab 1.0.0

TRUST 5 es el gate transversal de entrega. El checklist canónico está en
[trust5-checklist.md](../core/trust5-checklist.md) y la evidencia se registra en
`cp4-validation.md` usando
[validation-report-template.md](../templates/validation-report-template.md).

No marques un punto como aprobado sin evidencia. Usa `no aplica` únicamente con una
justificación revisable.

## T — Tested

- Ejecuta build, pruebas, lint y escaneos declarados en `verification`.
- Comprueba los criterios de aceptación de CP2.
- Registra comando, fecha, resultado y ubicación de la evidencia.

```bash
# Paquete fuente
./install/run-quality-gates.sh team-bootstrap/project-profile.local.yml .

# Producto instalado
.softlab/install/run-quality-gates.sh \
  .softlab/team-bootstrap/project-profile.local.yml \
  .
```

```powershell
pwsh -File .softlab/install/run-quality-gates.ps1 `
  -Profile .softlab/team-bootstrap/project-profile.local.yml `
  -RootDir .
```

## R — Readable

- Revisa nombres, estructura, documentación y mensajes de error.
- Confirma que el código y los identificadores estén en inglés.
- Confirma que la documentación funcional use el idioma declarado por el proyecto.
- Elimina instrucciones duplicadas o contradictorias.

## U — Unified

- Verifica que la implementación respete arquitectura, contratos y convenciones.
- Comprueba que CP3 contenga **Repo Paths** reales.
- Si hay OpenAPI, eventos o modelos compartidos, valida que no exista drift.
- Registra un ADR cuando haya una decisión técnica relevante.

## S — Secured

- Revisa secretos, permisos, logs, datos sensibles y dependencias.
- Ejecuta `secret_scan_cmd` si el equipo lo declaró.
- Aplica la política de contexto de datos cuando corresponda.
- Documenta hallazgos, mitigaciones y waivers aprobados.

## T — Trackable

- Enlaza ticket, CP2, CP3, código, pruebas, ADRs y despliegue.
- Actualiza `decision-log.md`, `risk-register.md` y `cp4-validation.md`.
- Conserva `work/features/` en control de versiones.
- Registra pendientes y riesgos residuales en CP5.

## Validación de gobierno

```bash
# Paquete fuente
./install/verify-governance.sh . \
  --feature work/features/<carpeta> \
  --strict

# Producto instalado
.softlab/install/verify-governance.sh .softlab \
  --feature work/features/<carpeta> \
  --strict
```

```powershell
pwsh -File .softlab/install/verify-governance.ps1 `
  -RootDir .softlab `
  -FeatureDir work/features/<carpeta> `
  -Strict
```

## Resultado

El reporte CP4 debe incluir:

- estado `pass`, `fail` o `no aplica` para cada dimensión;
- evidencia concreta;
- hallazgos y waivers;
- responsable de aceptación;
- decisión de avanzar, corregir o detener.

TRUST 5 no sustituye la revisión humana ni convierte un gate omitido en aprobado.
