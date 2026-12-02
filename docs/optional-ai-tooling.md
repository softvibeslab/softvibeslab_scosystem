# Skills De IA Opcionales

Herramientas open-source de terceros que **complementan** el ecosistema. Son opcionales: el marco funciona igual sin ellas. Operan en el nivel del IDE/copilot del desarrollador, no del paquete, asi que adoptarlas no rompe la agnosticidad de stack.

> Regla general: ninguna de estas skills sustituye los gates del marco (SPEC aprobada, TRUST 5, verify-governance). Solo hacen mas eficiente el trabajo del agente.

> **Revisión de comandos externos:** 2026-07-27. Confirma siempre el README oficial antes
> de instalar: estos proyectos publican versiones y métodos de instalación fuera del
> control del Softlab.

## Resumen Rapido

| Skill | Aporta en | Instalar si... | Evitar si... |
|---|---|---|---|
| Graphify | CP0-CP1 (contexto), CP3 (Repo Paths) | Trabajas sobre un repo grande o legado | El repo es trivial (pocos archivos) |
| Engram | CP5 (memoria), continuidad entre sesiones | Iteras la misma iniciativa en muchas sesiones | Manejas datos sensibles sin revisar que guarda |
| Caveman | Costo de tokens en chat | Quieres respuestas concisas y abaratar uso | Estas redactando artefactos (SRS/SPEC/ADR) |
| UI/UX Pro Max | Capa frontend: CP2 (diseño/NFR de UI), CP3 y ejecución del plan | Tu feature toca UI y no tienes diseñador/design system | Tu organización ya impone un design system propio |
| SuperClaude | Comandos `/sc:*` y personas en Claude Code | Usas Claude Code y quieres comandos estructurados | Tus roles ya los cubren los agentes del paquete y no usas Claude Code |

---

## Graphify — grafo de conocimiento del repo

- Repo: [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) (Apache-2.0/MIT)
- Que hace: convierte el repo completo (codigo, docs, SQL, PDFs, diagramas) en un grafo consultable. El agente pregunta `graphify query "que conecta X con Y"` en lugar de grepear archivos a ciegas.

### Donde ayuda en el ciclo

- **CP0-CP1**: entender un repo legado rapido (modulos, dependencias, "god nodes").
- **CP3**: llenar la seccion **Repo Paths** con rutas reales — ataca directamente el riesgo de que la IA invente APIs o rutas.
- El grafo se genera en `graphify-out/`. Versionarlo es una decisión del equipo: primero
  revisa si expone nombres, estructura o documentación que no deban compartirse.

### Instalar

```bash
uv tool install graphifyy        # alternativa: pipx install graphifyy
graphify install --project       # registra la skill en el proyecto
# Opcional, por plataforma:
graphify install --project --platform codex
graphify cursor install --project
```

### Precauciones

- El análisis estructural de código es local (tree-sitter). El procesamiento semántico
  de documentos o medios puede usar un backend configurado; revisa qué contenido saldrá
  del equipo antes de habilitarlo.
- Regenera el grafo tras refactors grandes o quedara desactualizado.

---

## Engram — memoria persistente del agente

- Repo: [Gentleman-Programming/engram](https://github.com/Gentleman-Programming/engram)
- Que hace: guarda decisiones, errores y contexto de sesión en SQLite **local** y los
  expone por CLI, API y MCP a distintos agentes.

### Donde ayuda en el ciclo

- **CP5**: complementa la memoria de sesion y el decision log que el cierre ya exige — el agente recuerda lo decidido sin que repitas contexto.
- **Continuidad**: iniciativas largas (varias sesiones sobre la misma feature) arrancan donde quedaron.
- **TRUST 5 (Trackable)**: refuerza trazabilidad de decisiones entre sesiones.

### Instalar

```bash
# Instala primero el binario según el sistema; en macOS:
brew install gentleman-programming/tap/engram

# Configura únicamente el agente que uses:
engram setup codex
engram setup cursor
engram setup vscode-copilot
```

Para Claude Code, el proyecto también publica su plugin:

```bash
claude plugin marketplace add Gentleman-Programming/engram
claude plugin install engram
```

### Precauciones

- La configuración estándar usa MCP por `stdio`; el agente inicia el proceso.
- La memoria es local por defecto, pero igual aplica privacy by default: no dejes que
  guarde secretos ni datos de cliente. Revisa/limpia memorias antes de compartir máquina
  o repo.

---

## Caveman — respuestas concisas, menos tokens

- Repo: [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) (MIT)
- Que hace: instruye al agente a responder sin relleno ni cortesias, recortando ~65-75% de tokens de salida con la misma precision tecnica.

### Donde ayuda

- Abarata el uso diario del copilot (chat, debugging, preguntas rapidas).
- Sesiones largas de implementacion donde el costo de tokens importa.

### Instalar

```bash
npx skills add JuliusBrussee/caveman -a cursor    # Cursor (archivo de regla)
```

### Precaucion importante

**No usarlo al redactar artefactos del ciclo** (intake, SRS, SPEC, ADR, validation report): el marco exige documentacion funcional clara en el idioma del proyecto, y el estilo telegrafico la degrada. Activalo para conversar, desactivalo para documentar.

---

## UI/UX Pro Max — inteligencia de diseno para la capa frontend

- Repo: [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) (open source)
- Que hace: base de conocimiento de diseño consultable por el agente — estilos de UI,
  paletas, tipografía, gráficas, accesibilidad, estados y anti-patrones— más un generador
  de design systems.

### Donde ayuda en el ciclo

- **CP2 (capa frontend/web-ui)**: ayuda a concretar NFRs de UI (accesibilidad, estados vacios/carga/error) y decisiones visuales en la SPEC en vez de dejarlas implicitas.
- **Después de CP3**: ayuda a ejecutar el plan con una UI consistente con el design
  system aprobado.
- **TRUST 5 / validacion**: sus chequeos pre-entrega contra anti-patrones de UI complementan los criterios del layer pack frontend (estados de UI, accesibilidad basica).
- Complementa al agente `frontend-ui-specialist` del paquete: el agente define el proceso; esta skill aporta el conocimiento de diseno.

### Instalar

```bash
npm install -g ui-ux-pro-max-cli
uipro init --ai cursor      # o claude, windsurf, gemini, all...
```

Se activa sola cuando la peticion tiene intencion de UI/UX (build, design, review, fix de interfaz).

### Precauciones

- Si tu organizacion ya tiene design system propio, configura/limita la skill para que no lo contradiga (o no la uses: el design system corporativo manda).
- Las decisiones visuales relevantes siguen yendo a la SPEC (CP2); la skill no sustituye la aprobacion humana de diseno.

---

## SuperClaude — comandos y personas para Claude Code

- Repo: [SuperClaude-Org/SuperClaude_Framework](https://github.com/SuperClaude-Org/SuperClaude_Framework) (MIT)
- Que hace: extiende **Claude Code** con comandos slash estructurados (`/sc:research`,
  `/sc:brainstorm`, `/sc:implement`, `/sc:test`, `/sc:pm`...), personas especializadas,
  integración MCP y optimización del flujo.

### Donde ayuda en el ciclo

- **Flujo de trabajo**: sus comandos dan estructura a sesiones largas de implementacion (analizar antes de implementar, probar despues), reforzando el orden del ciclo.
- **Después de CP3**: el enrutado automático de personas elige el especialista según la
  tarea, similar a invocar los agentes del paquete.

### Solapamiento con el paquete (importante)

El ecosistema **ya incluye** agentes por rol (`agents-neutral/`, `.cursor/agents/`: backend-api-expert, security, qa-test-strategist...). Las personas de SuperClaude cumplen una funcion parecida:

- Si trabajas en **Cursor**, los agentes del paquete bastan; SuperClaude no aplica (es para Claude Code).
- Si trabajas en **Claude Code**, SuperClaude aporta los comandos y la seleccion automatica de persona; aun asi, las reglas del marco (`CLAUDE.md`, SPEC como contrato, TRUST 5) siguen mandando sobre cualquier persona.

### Instalar

```bash
pipx install superclaude
superclaude install
superclaude doctor
```

### Precauciones

- Sus personas no sustituyen los roles/aprobaciones del marco: una persona "architect" no aprueba una SPEC; eso es humano.
- Hay forks y variantes con nombres parecidos (SuperGemini, super-claude); usa el repo oficial SuperClaude-Org.

---

## Criterio De Adopcion

1. Son skills del desarrollador, no del marco: cada quien decide; no agregan pasos al ciclo CP0-CP5.
2. Si tu equipo las adopta de forma oficial, registralo en el decision log del equipo (o un ADR corto si condiciona el flujo).
3. Aplica siempre `core/trust5-checklist.md` y privacy by default: ninguna skill debe introducir secretos, datos reales o evidencia sin sanitizar.
