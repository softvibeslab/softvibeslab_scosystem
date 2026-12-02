# Threat Model Template

**Feature:** `<feature-name>`  
**Owner (Security):** `<owner>`  
**Date:** `<yyyy-mm-dd>`

> Modelo de amenazas ligero basado en STRIDE. Obligatorio si la feature toca auth, datos sensibles o superficie externa.

## 1. Assets

| Asset | Sensitivity | Notes |
|---|---|---|
| `<dato/credencial/servicio>` | `<high/med/low>` | `<nota>` |

## 2. Trust Boundaries

`<describe entradas externas, limites entre cliente/servidor/terceros>`

## 3. Data Flow (text)

```text
<actor> -> <componente> -> <almacenamiento>
```

## 4. STRIDE Threats

| Category | Threat | Affected Asset | Mitigation | Status |
|---|---|---|---|---|
| Spoofing | `<amenaza>` | `<asset>` | `<control>` | `<open/mitigated>` |
| Tampering | `<amenaza>` | `<asset>` | `<control>` | `<open/mitigated>` |
| Repudiation | `<amenaza>` | `<asset>` | `<control>` | `<open/mitigated>` |
| Information Disclosure | `<amenaza>` | `<asset>` | `<control>` | `<open/mitigated>` |
| Denial of Service | `<amenaza>` | `<asset>` | `<control>` | `<open/mitigated>` |
| Elevation of Privilege | `<amenaza>` | `<asset>` | `<control>` | `<open/mitigated>` |

## 5. Secrets & Config

- [ ] Sin secretos hardcoded.
- [ ] Secretos via gestor/entorno.
- [ ] Dependencias revisadas (SBOM / vuln scan).

## 6. Residual Risk

`<riesgo que queda y por que se acepta o no>`
