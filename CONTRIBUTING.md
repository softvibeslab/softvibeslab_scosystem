# Contributing

Gracias por mejorar el Softlab. Este paquete es **neutral**: se puede compartir sin exponer clientes, datos ni credenciales. Toda contribucion debe preservar esa propiedad.

## Reglas De Oro

1. **Neutralidad.** No agregues fuentes crudas, datos reales, SQL crudo, credenciales,
   logs privados ni nombres de clientes. Una excepción requiere aprobación explícita y
   registro en `install/neutral-allowlist.txt`.
2. **Idioma.** Documentacion funcional en espanol; codigo, commits e identificadores en ingles.
3. **Estructura estable.** Una capa nueva debe ser indistinguible en estructura de las existentes (`docs/how-to-create-layer-pack.md`).
4. **Trazabilidad.** Cambios relevantes citan spec, ADR o decision log.
5. **Aislamiento.** Este repositorio solo recibe artefactos que mantienen el marco.
   Specs, ADRs, decisiones, rutas y evidencia de productos consumidores viven en sus
   propios repositorios; ver `docs/project-isolation.md`.

## Flujo De Contribucion

1. Abre un issue con la plantilla adecuada (`feature` o `bug`).
2. Para cambios > 2 dias, crea una SPEC con `templates/spec-template.md`.
3. Trabaja en una rama `feature/<slug>` o `fix/<slug>`.
4. Antes del PR, corre las verificaciones:
   - `install/verify-neutral-package.sh` (o `.ps1`) — neutralidad.
   - `install/verify-governance.sh` (o `.ps1`) — gates de gobierno.
5. Abre el PR; completa `.github/pull_request_template.md` con TRUST 5.

## Checklist Antes Del PR

- [ ] Sin marcadores de cliente ni datos reales.
- [ ] Plantillas y docs en el idioma correcto.
- [ ] Si agregas capa, incluye los 4 archivos requeridos.
- [ ] Si cambias una decision, agrega ADR o decision log.
- [ ] Actualiza `MANIFEST.txt` y `CHANGELOG.md`.
- [ ] TRUST 5 completo.

## Portabilidad / Rebrand

La metodologia es neutral y reusable por cualquier organizacion. La marca del paquete es "Softlab" (o "Softlab" en ingles). Para adoptarla bajo tu nombre:

```bash
./install/rebrand.sh "Acme 360"
```

```powershell
pwsh -File ./install/rebrand.ps1 -NewName "Acme 360"
```

Reemplaza "Softlab" / "Softlab" en docs, adaptadores y scripts. Corre los verificadores despues.

## Versionado

El paquete usa SemVer en `VERSION`:

- **MAJOR**: cambia el patron, los checkpoints o rompe estructura de capas.
- **MINOR**: agrega plantillas, capas, adaptadores o docs sin romper.
- **PATCH**: correcciones y aclaraciones.

Registra todo cambio visible en `CHANGELOG.md`.
