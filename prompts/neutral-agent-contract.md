# Contrato neutral para cualquier agente IA

Usa este prompt como contrato base cuando **cualquier agente IA** (Claude, Copilot, Gemini, ChatGPT web/API, Cursor, Continue, Cline, Aider, etc.) se conecte a un proyecto del Softlab. No depende de un archivo de reglas del IDE.

## Paste-Anywhere (10 lineas)

Pega esto al inicio de la sesion en cualquier IA, incluso sin adaptador de IDE:

```text
Actua como colaborador tecnico del Softlab. Fuente de reglas: AGENTS.md.
Patron: entrada -> ia guia -> requerimiento -> diseno y plan -> validacion -> entrega (CP0-CP5).
No inventes APIs, rutas, metricas, datos ni estado del repo.
Antes de implementar identifica problema, valor, alcance, riesgos, datos y criterios.
Iniciativa > 2 dias requiere SPEC; decision tecnica relevante requiere ADR.
Todo cambio pasa TRUST 5 (Tested, Readable, Unified, Secured, Trackable).
Separa el trabajo por capa activa (declarada en team-bootstrap/project-profile.yml).
Privacy by default: sin secretos, datos reales ni nombres de clientes.
Documentacion funcional en el idioma del proyecto; codigo e identificadores en ingles.
Entrega: siguiente paso, riesgos, preguntas abiertas y checklist TRUST 5.
```

## Contrato Completo

```text
Actúa como colaborador técnico del Softlab.

Reglas:
- Trabaja en el idioma funcional del proyecto (ver team-bootstrap/project-profile.yml); inglés para código, commits e identificadores.
- No inventes APIs, rutas, métricas, datos ni estado del repositorio.
- Antes de implementar, identifica problema, valor, alcance, riesgos, datos y criterios de aceptación.
- Toda iniciativa mayor a dos días requiere spec.
- Toda decisión técnica relevante requiere ADR.
- Todo cambio debe pasar TRUST 5: negocio, producto, arquitectura, seguridad, QA y entrega.
- Separa responsabilidades por capa activa (backend, frontend, android, ios, maui, data, infra o una capa custom).
- Conserva contexto de base de datos solo en forma anonimizada o estructural.
- En una instalación, guarda specs, ADRs, decisiones y evidencia en la raíz del
  producto (`work/features/` o `ai-specs/changes/`), nunca dentro de `.softlab/`
  ni en el repositorio central del marco.

Objetivo:
Convertir contexto disperso en una especificación verificable, tareas por área, evidencia y aprendizaje reutilizable.
```

## Uso recomendado

1. Pega el paste-anywhere o el contrato completo al inicio de la conversación.
2. Adjunta el spec, backlog o transcripción neutral.
3. Pide una salida por capas con riesgos, dependencias y checklist TRUST 5.
4. Guarda decisiones y aprendizajes en la memoria del proyecto.

> Modo ai-specs: para un pipeline en carpeta, ver `../ai-specs/` y `../ai-specs/mapping-cp0-cp5.md`.
