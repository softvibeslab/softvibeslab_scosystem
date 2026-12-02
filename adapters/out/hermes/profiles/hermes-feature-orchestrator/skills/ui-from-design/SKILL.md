---
name: ui-from-design
description: "Lleva un diseno aprobado (mockup, prototipo o captura) a implementacion de UI reutilizando el design system aprobado - gate de design system, decision explicita de tecnologia de UI, mapeo componente/token, estados (carga, vacio, error), accesibilidad y seguridad contra regresiones. Usar al implementar o revisar pantallas en web, movil o escritorio."
---

# Diseno A UI

De un diseno aprobado a una UI implementada sin reinventar la base visual ni romper lo
existente. Apoyo: agentes `frontend-ui-specialist` o `mobile-architect`.

## Pasos

1. **Gate de design system** (antes de CP3):
   - Si no existe una version aprobada del design system del producto (tokens, tipografia,
     espaciado, componentes compartidos), propone primero su aprobacion como decision
     (ADR o decision log) y no disenes pantallas sobre una base no aprobada.
   - Si existe, cita su version y reutiliza sus componentes y tokens; solo se crea el
     diseno de la pantalla o modulo pedido. Cambiar la base requiere excepcion aprobada.
2. **Decision de tecnologia de UI**: si el usuario no la eligio y el modulo admite mas de
   una (p. ej. vistas declarativas vs imperativas, framework de componentes), pregunta y
   espera la respuesta antes de editar codigo. Registra la decision en el plan CP3 o en el
   `ftd.md`, incluyendo si la migracion es aditiva.
3. **Mapeo**: por cada elemento del diseno, componente y token del design system; los
   huecos se registran como tareas, no se resuelven de memoria.
4. **Estados obligatorios**: carga, vacio, error, exito, sin permisos o sin red cuando
   aplique; accesibilidad (contraste, foco, lector de pantalla, tamanos tactiles) e i18n.
5. **Seguridad contra regresiones**: no cambies contratos publicos, nombres de
   identificadores usados por pruebas o integraciones, rutas, navegacion, escrituras de
   datos ni validaciones existentes. La UI existente sigue siendo el runtime hasta que se
   apruebe migrarla.
6. **Pruebas primero**: casos de UI y de regresion del flujo existente (`/test-plan`);
   pruebas de componente o de interfaz donde el stack lo permita y verificacion manual con
   evidencia (capturas antes/despues) en `/qa-validate`.
7. **Registra** en CP3/FTD: version de design system, decision de tecnologia, mapeo y
   pendientes.

## Reglas

- El diseno aprobado es contrato: diferencias visibles se reportan, no se improvisan.
- Sin datos reales en capturas ni fixtures.
