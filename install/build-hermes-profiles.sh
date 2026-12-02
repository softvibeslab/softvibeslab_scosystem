#!/usr/bin/env bash
# Genera un perfil de Hermes Agent (profile distribution) por cada agente neutral.
# Equivalente Windows: install/build-hermes-profiles.ps1
#
# Fuentes de verdad (las mismas que install/build-adapters.*):
#   agents-neutral/<agente>.md  -> adapters/out/hermes/profiles/<agente>/SOUL.md
#   skills-neutral/<skill>.md   -> adapters/out/hermes/profiles/<agente>/skills/<skill>/SKILL.md
#   rules-neutral/ (siempre activas, sin `paths:`) -> seccion "Reglas siempre activas" del SOUL
#   VERSION                     -> version del distribution.yaml
#
# Roles:
#   - Orquestador: agente cuyo nombre termina en `-orchestrator`. Recibe TODAS las skills,
#     la skill `softlab-roster` (brief completo de cada especialista) y la seccion de
#     delegacion con `delegate_task`. El orquestador con `delegation: root` en su frontmatter
#     puede delegar tambien en otros orquestadores (requiere delegation.max_spawn_depth >= 2);
#     los demas orquestadores solo delegan en especialistas.
#   - Especialista: cualquier otro agente. Recibe solo las skills de su frontmatter `skills:`.
#
# Uso:
#   ./install/build-hermes-profiles.sh            # regenera adapters/out/hermes/
#   ./install/build-hermes-profiles.sh --check    # NO escribe: exit 1 si hay drift
#
# Instalar un perfil en Hermes (no lo hace este script):
#   hermes profile install adapters/out/hermes/profiles/<agente> --name <agente>
# Regla: nunca edites adapters/out/hermes/ a mano; edita la fuente neutral y re-ejecuta.

set -euo pipefail
package_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out_rel="adapters/out/hermes"

check=0
[ "${1:-}" = "--check" ] && check=1

if [ "$check" -eq 1 ]; then
  out_root="$(mktemp -d)"
else
  out_root="$package_dir"
  rm -rf "${package_dir:?}/$out_rel"
fi
trap '[ "$check" -eq 1 ] && rm -rf "$out_root"; true' EXIT

version="$(tr -d '[:space:]' < "$package_dir/VERSION" 2>/dev/null || true)"
[ -n "$version" ] || version="0.0.0"

fm_value() { # fm_value <file> <key>
  awk -v key="$2" '
    NR==1 && $0=="---" { fm=1; next }
    fm && $0=="---" { exit }
    fm && index($0, key ":")==1 { sub(key ": *", ""); print; exit }
  ' "$1"
}

body_of() { # contenido despues del frontmatter
  awk 'NR==1 && $0=="---" { fm=1; next } fm==1 && $0=="---" { fm=2; next } fm==2 || fm==0 { print }' "$1"
}

has_paths() { # 0 si el frontmatter declara paths:
  awk 'NR==1 && $0=="---" { fm=1; next } fm && $0=="---" { exit } fm && /^paths:/ { found=1 } END { exit !found }' "$1"
}

trim_blank() {
  awk 'NF || started { started=1; buf[++n]=$0 }
       END { last=n; while (last>0 && buf[last] ~ /^[[:space:]]*$/) last--; for (i=1;i<=last;i++) print buf[i] }'
}

yaml_str() { # cadena YAML entre comillas dobles
  printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"
}

agent_name() { # nombre sin sufijo -neutral
  local n; n="$(fm_value "$1" name)"; [ -n "$n" ] || n="$(basename "$1" .md)"
  printf '%s' "${n%-neutral}"
}

skill_file() { # skill_file <skill-name> -> ruta de la fuente neutral o vacio
  local f n
  for f in "$package_dir"/skills-neutral/*.md; do
    [ "$(basename "$f")" = "README.md" ] && continue
    n="$(fm_value "$f" name)"; [ -n "$n" ] || n="$(basename "$f" .md)"
    [ "$n" = "$1" ] && { printf '%s' "$f"; return 0; }
  done
  return 0
}

all_skills() {
  local f n
  for f in $(ls "$package_dir"/skills-neutral/*.md | LC_ALL=C sort); do
    [ "$(basename "$f")" = "README.md" ] && continue
    n="$(fm_value "$f" name)"; [ -n "$n" ] || n="$(basename "$f" .md)"
    printf '%s\n' "$n"
  done
}

delegates_to() { # delegates_to <orquestador> <otro> -> 0 si <otro> aparece en su roster
  [ "$1" = "$2" ] && return 1
  case "$(agent_name "$2")" in
    *-orchestrator) [ "$(fm_value "$1" delegation)" = "root" ] ;;
    *) return 0 ;;
  esac
}

agent_files() {
  local f
  for f in $(ls "$package_dir"/agents-neutral/*.md | LC_ALL=C sort); do
    [ "$(basename "$f")" = "README.md" ] && continue
    printf '%s\n' "$f"
  done
}

write_out() { # write_out <rel> ; contenido por stdin
  local path="$out_root/$1"
  mkdir -p "$(dirname "$path")"
  cat > "$path"
}

rules_block() {
  local f first=1
  for f in $(ls "$package_dir"/rules-neutral/*.md 2>/dev/null | LC_ALL=C sort); do
    [ "$(basename "$f")" = "README.md" ] && continue
    has_paths "$f" && continue
    [ "$first" -eq 1 ] || printf '\n'
    body_of "$f" | trim_blank
    first=0
  done
}

emit_skill() { # emit_skill <skill-name> <profile-rel>
  local src desc
  src="$(skill_file "$1")"
  [ -n "$src" ] || { echo "ERROR: skill '$1' no existe en skills-neutral/" >&2; exit 1; }
  desc="$(fm_value "$src" description)"
  {
    printf -- '---\nname: %s\ndescription: %s\n---\n' "$1" "$(yaml_str "$desc")"
    body_of "$src"
  } | write_out "$2/skills/$1/SKILL.md"
}

gitignore_content() {
  cat <<'EOF'
# GENERADO por install/build-hermes-profiles.*. Excluye secretos y datos de usuario.
auth.json
.env
.env.EXAMPLE
state.db
state.db-shm
state.db-wal
gateway.pid
gateway_state.json
processes.json
auth.lock
active_profile
memories/
sessions/
logs/
plans/
workspace/
home/
image_cache/
audio_cache/
document_cache/
cache/
checkpoints/
sandboxes/
backups/
local/
cron/*
!cron/jobs.json
skills/.*
EOF
}

rules="$(rules_block)"
profile_count=0
orchestrator_count=0

while IFS= read -r f; do
  name="$(agent_name "$f")"
  desc="$(fm_value "$f" description)"
  rel="$out_rel/profiles/$name"
  case "$name" in *-orchestrator) role=orchestrator ;; *) role=specialist ;; esac

  {
    printf 'name: %s\n' "$name"
    printf 'version: %s\n' "$version"
    printf 'description: %s\n' "$(yaml_str "$desc")"
    printf 'author: "Softlab"\n'
    printf 'license: "MIT"\n'
  } | write_out "$rel/distribution.yaml"

  gitignore_content | write_out "$rel/.gitignore"

  {
    printf '<!-- GENERADO desde agents-neutral/%s y rules-neutral/ por install/build-hermes-profiles.*; no editar a mano. -->\n\n' "$(basename "$f")"
    body_of "$f" | trim_blank
    printf '\n## Contexto de operacion en Hermes\n\n'
    printf -- '- Perfil `%s` del Softlab (%s).\n' "$name" "$( [ "$role" = orchestrator ] && echo orquestador || echo especialista )"
    printf -- '- Trabajas sobre el repo del producto. El marco vive en `.softlab/` (producto instalado)\n'
    printf -- '  o en la raiz (repo del marco); los scripts `install/...` se resuelven desde ahi.\n'
    printf -- '- El estado y la evidencia viven en los documentos de la feature, no en la conversacion.\n'
    printf -- '- Documentacion funcional en el idioma del proyecto; codigo, commits e identificadores en ingles.\n'
    if [ "$role" = orchestrator ]; then
      printf '\n## Delegacion a especialistas\n\n'
      printf -- '- Delegas con `delegate_task`. Si el plugin `advanced-delegation` esta activo con\n'
      printf -- '  `delegation.backend: profile_routes`, enruta al perfil del especialista por su nombre.\n'
      printf -- '- Sin ese plugin, incluye en `context` el brief del especialista (skill `softlab-roster`).\n'
      printf -- '- Cada delegacion lleva: objetivo, carril, checkpoint, artefactos de entrada, salida\n'
      printf -- '  esperada y criterio de terminado. El subagente no ve esta conversacion.\n'
      printf -- '- Los subagentes no pueden preguntar a la persona: las preguntas abiertas vuelven a ti\n'
      printf -- '  y tu las haces. Las aprobaciones humanas (PO, checkpoints) nunca se delegan.\n'
      printf -- '- Antes de cerrar, TRUST 5 con evidencia ejecutada; un hallazgo que bloquea se verifica\n'
      printf -- '  con `finding-verifier`.\n'
      printf '\n### Especialistas disponibles\n\n| Perfil | Cuando delegarle |\n|---|---|\n'
      while IFS= read -r g; do
        delegates_to "$f" "$g" || continue
        n2="$(agent_name "$g")"
        printf '| `%s` | %s |\n' "$n2" "$(fm_value "$g" description)"
      done < <(agent_files)
    fi
    printf '\n## Reglas siempre activas\n\n%s\n' "$rules"
  } | write_out "$rel/SOUL.md"

  if [ "$role" = orchestrator ]; then
    while IFS= read -r s; do emit_skill "$s" "$rel"; done < <(all_skills)
    {
      printf -- '---\nname: softlab-roster\ndescription: %s\n---\n' \
        "$(yaml_str "Brief completo de cada especialista del Softlab. Usar al delegar con delegate_task para pasar el rol en context cuando no hay profile_routes.")"
      printf '\n# Roster de especialistas del Softlab\n'
      printf '\nGENERADO desde agents-neutral/ por install/build-hermes-profiles.*; no editar a mano.\n'
      while IFS= read -r g; do
        delegates_to "$f" "$g" || continue
        n2="$(agent_name "$g")"
        printf '\n---\n\n## `%s`\n\n%s\n\n' "$n2" "$(fm_value "$g" description)"
        body_of "$g" | trim_blank | sed 's/^#/###/'
      done < <(agent_files)
    } | write_out "$rel/skills/softlab-roster/SKILL.md"
    orchestrator_count=$((orchestrator_count + 1))
  else
    skills_csv="$(fm_value "$f" skills)"
    if [ -n "$skills_csv" ]; then
      printf '%s\n' "$skills_csv" | tr ',' '\n' | sed 's/^ *//; s/ *$//' | while IFS= read -r s; do
        [ -n "$s" ] && emit_skill "$s" "$rel"
      done
    fi
  fi
  profile_count=$((profile_count + 1))
done < <(agent_files)

if [ "$check" -eq 0 ]; then
  echo "Perfiles Hermes generados: $profile_count ($orchestrator_count orquestadores) en $out_rel/profiles/"
  echo "Instala uno con: hermes profile install $out_rel/profiles/<agente> --name <agente>"
  exit 0
fi

if diff -r <(cd "$out_root/$out_rel" 2>/dev/null && find . -type f | LC_ALL=C sort) \
           <(cd "$package_dir/$out_rel" 2>/dev/null && find . -type f | LC_ALL=C sort) > /dev/null \
   && diff -r "$out_root/$out_rel" "$package_dir/$out_rel" > /dev/null; then
  echo "OK: perfiles Hermes sincronizados con la fuente neutral ($profile_count perfiles)."
  exit 0
fi
echo "DRIFT: adapters/out/hermes/ no coincide con la fuente neutral:"
diff -rq "$out_root/$out_rel" "$package_dir/$out_rel" 2>&1 | sed "s#$out_root/##; s#$package_dir/##; s/^/  - /" || true
echo "Corre install/build-hermes-profiles.sh (sin --check) y commitea el resultado."
exit 1
