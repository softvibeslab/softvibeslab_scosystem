---
name: adr
description: "Documenta una decision tecnica relevante como ADR con la plantilla oficial. Usar cuando se elige stack, patron, libreria o arquitectura."
---

# ADR

Toda decision tecnica relevante requiere ADR.

## Pasos

1. Identifica: decision, contexto, alternativas consideradas y consecuencias.
2. Crea el documento desde `templates/adr-template.md` (o `templates/business-adr-template.md` si la decision es de negocio) en la carpeta de la feature o del repo segun aplique.
3. Numera secuencialmente y enlaza la SPEC o feature que lo origina.
4. Registra la entrada en el decision log (`templates/decision-log-template.md`) si el proyecto lo usa.
5. Estado inicial: `proposed`; solo un humano lo pasa a `accepted`.

## Reglas

- Una decision por ADR.
- Alternativas descartadas se documentan con la razon del descarte.
- Sin datos sensibles ni nombres de clientes.
