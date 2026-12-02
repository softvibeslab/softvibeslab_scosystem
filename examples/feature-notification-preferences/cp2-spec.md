# Spec (CP2)

**Status:** approved  
**Feature:** `notification-preferences`  
**Product:** `generic-ops-app`  
**Owner:** `Architecture (ARCH)`  
**Date:** `2026-05-08`  
**SRS:** `cp1-srs.md`

> Ejemplo ficticio y neutral. Salida de CP2.

## 1. Problem

Operadores sin control sobre que notificaciones reciben; silencian la app y pierden avisos criticos.

## 2. Users And Areas

| User / Area | Need |
|---|---|
| Operador | Configurar categorias de notificacion |
| Supervisor | Garantizar entrega de avisos criticos |

## 3. Goal

Reducir en 50% los tickets por exceso de notificaciones en 60 dias, sin perder entrega de avisos criticos.

## 4. Scope

Included:

- Endpoint para leer y actualizar preferencias por cuenta.
- Pantalla de ajustes con toggles por categoria.
- Categoria critica bloqueada (siempre activa).

Excluded:

- Email y SMS.
- Notificaciones nuevas.
- Preferencia por dispositivo.

## 5. Requirements (Functional)

- REQ-001: When el usuario abre ajustes, the system shall mostrar sus preferencias por categoria.
- REQ-002: If una categoria es `critical`, the system shall impedir desactivarla y mostrarla como bloqueada.
- REQ-003: When el usuario guarda preferencias, the system shall aplicarlas a su cuenta en todos los dispositivos.
- REQ-004: If el usuario no esta autorizado para una cuenta, the system shall responder 403 sin filtrar datos.

## 5b. Requirements (Non-Functional)

| Type | Requirement | Target | Verified In |
|---|---|---|---|
| Performance | NFR-001: latencia GET/PUT preferencias | p95 < 300 ms | CP4 integration suite |
| Security | NFR-002: autorizacion por cuenta en todo endpoint | 403 sin fuga de datos | CP4 security review |
| Availability | NFR-003: lectura de preferencias degradable | fallback a defaults seguros | CP4 |

## 5c. Security Considerations

- Datos sensibles: id de cuenta (hasheado en logs); sin contenido de notificacion almacenado.
- Autorizacion: solo la cuenta propietaria lee/escribe sus preferencias (REQ-004).
- Threat model: `threat-model.md` (en esta carpeta).
- Sin secretos ni datos reales en la spec.

## 6. RACI

- Accountable: `Product (PM)`
- Responsible: `Backend, Frontend`
- Consulted: `Security, QA`
- Informed: `Support, DevOps`

## 7. Layer Profile

Use:

- backend
- frontend

## 8. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Desactivar avisos criticos | High | REQ-002 categoria critica no editable |
| Fuga de preferencias de otra cuenta | High | REQ-004 autorizacion por cuenta |

## 9. Acceptance Criteria

- [ ] Un operador ve sus categorias y cambia toggles no criticos.
- [ ] La categoria critica aparece bloqueada y no se puede desactivar.
- [ ] Un cambio se refleja en un segundo dispositivo de la misma cuenta.
- [ ] Un usuario no autorizado recibe 403 sin datos.

## Plan De Pruebas

Ver `cp3-implementation-plan.md` y el detalle en el test plan derivado de `../../templates/test-plan-template.md`.
