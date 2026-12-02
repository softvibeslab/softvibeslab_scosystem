# Threat Model

**Feature:** `notification-preferences`  
**Owner (Security):** `Security (SEC)`  
**Date:** `2026-05-12`

> Ejemplo ficticio y neutral.

## 1. Assets

| Asset | Sensitivity | Notes |
|---|---|---|
| Preferencias de notificacion | med | vinculadas a una cuenta |
| Identidad de cuenta | high | autorizacion |

## 2. Trust Boundaries

Cliente (app) -> API de preferencias -> almacenamiento por cuenta. La frontera critica es la autorizacion: el cliente solo puede leer/escribir su propia cuenta.

## 3. Data Flow (text)

```text
operador -> app -> /preferences/notifications -> NOTIFICATION_PREFERENCE
```

## 4. STRIDE Threats

| Category | Threat | Affected Asset | Mitigation | Status |
|---|---|---|---|---|
| Spoofing | Suplantar otra cuenta | Identidad | Token por cuenta, 403 si no coincide (REQ-004) | mitigated |
| Tampering | Sobrescritura concurrente | Preferencias | PUT idempotente con version (FND-002) | mitigated |
| Information Disclosure | Leer preferencias ajenas | Preferencias | Autorizacion por cuenta | mitigated |
| Elevation of Privilege | Editar categoria critica | Preferencias | Categoria critica no editable (REQ-002) | mitigated |

## 5. Secrets & Config

- [x] Sin secretos hardcoded.
- [x] Secretos via gestor/entorno.
- [x] Dependencias revisadas.

## 6. Residual Risk

Bajo. El riesgo principal (desactivar avisos criticos) queda eliminado por diseno via REQ-002.
