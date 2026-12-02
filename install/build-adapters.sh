#!/usr/bin/env bash
# Genera los artefactos por herramienta desde las fuentes neutrales (Linux / macOS).
# Equivalente a install/build-adapters.ps1.
#
# Fuentes de verdad:
#   agents-neutral/  -> .claude/agents/
#   skills-neutral/  -> .claude/skills/<name>/SKILL.md  y  adapters/out/codex-prompts/
#   rules-neutral/   -> .claude/rules/
#   rules-neutral/ siempre activas (sin `paths:`) -> bloque marcado `softlab:workflow` en
#                    AGENTS.md, GEMINI.md, .github/copilot-instructions.md, .cursorrules,
#                    .windsurfrules, .clinerules, .continue/rules/softlab.md
#                    y .cursor/rules/softlab-workflow.mdc (archivo completo generado)
#
# Uso:
#   ./install/build-adapters.sh            # regenera los adapters
#   ./install/build-adapters.sh --check    # NO escribe: falla (exit 1) si lo generado
#                                          # diverge de la fuente neutral (anti-drift)
#
# Frontmatter neutral soportado:
#   Agentes: name, description, tools, model, skills (lista separada por comas -> se precargan)
#   Skills:  name, description, context (p.ej. fork), disable-model-invocation, allowed-tools
#
# Nota: .cursor/agents/ y .cursor/rules/ son adaptadores mantenidos a mano, salvo
# .cursor/rules/softlab-workflow.mdc. En los adaptadores de reglas solo el bloque
# `softlab:workflow` es generado; el resto del archivo sigue siendo manual.
# Regla: nunca edites las carpetas generadas; edita la fuente neutral y re-ejecuta.

set -euo pipefail
package_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# En un repo de producto el paquete vive en <repo>/.softlab/ y los artefactos de
# Claude (.claude/*) van al RAIZ del repo (donde Claude Code los lee).
if [ "$(basename "$package_dir")" = ".softlab" ]; then
  claude_root="$(dirname "$package_dir")"
else
  claude_root="$package_dir"
fi

target_path() { # ruta real en el repo para una ruta relativa generada
  case "$1" in
    .claude/*) printf '%s/%s' "$claude_root" "$1" ;;
    @root/*)   printf '%s/%s' "$claude_root" "${1#@root/}" ;;
    *)         printf '%s/%s' "$package_dir" "$1" ;;
  esac
}

check=0
[ "${1:-}" = "--check" ] && check=1

if [ "$check" -eq 1 ]; then
  out_root="$(mktemp -d)"
else
  out_root=""
fi

generated_list="$(mktemp)"
cleanup() { rm -f "$generated_list"; [ "$check" -eq 1 ] && [ -n "$out_root" ] && rm -rf "$out_root"; return 0; }
trap cleanup EXIT

fm_value() { # fm_value <file> <key>
  awk -v key="$2" '
    NR==1 && $0=="---" { fm=1; next }
    fm && $0=="---" { exit }
    fm && index($0, key ":")==1 { sub(key ": *", ""); print; exit }
  ' "$1"
}

body_of() { # body_of <file>  -> contenido despues del frontmatter
  awk 'NR==1 && $0=="---" { fm=1; next } fm==1 && $0=="---" { fm=2; next } fm==2 || fm==0 { print }' "$1"
}

emit_fm() { # emit_fm <file> <name> <desc> <passthrough keys...>
  local f="$1" name="$2" desc="$3"; shift 3
  printf -- '---\nname: %s\ndescription: %s\n' "$name" "$desc"
  local key val
  for key in "$@"; do
    val="$(fm_value "$f" "$key")"
    [ -n "$val" ] || continue
    if [ "$key" = "skills" ]; then
      printf 'skills:\n'
      printf '%s\n' "$val" | tr ',' '\n' | while IFS= read -r s; do
        s="$(printf '%s' "$s" | sed 's/^ *//; s/ *$//')"
        [ -n "$s" ] && printf '  - %s\n' "$s"
      done
    else
      printf '%s: %s\n' "$key" "$val"
    fi
  done
  printf -- '---\n'
}

write_generated() { # write_generated <rel> ; contenido por stdin
  local rel="$1" path
  if [ -n "$out_root" ]; then path="$out_root/$rel"; else path="$(target_path "$rel")"; fi
  mkdir -p "$(dirname "$path")"
  cat > "$path"
  echo "$rel" >> "$generated_list"
}

agent_count=0
for f in "$package_dir"/agents-neutral/*.md; do
  base="$(basename "$f")"
  [ "$base" = "README.md" ] && continue
  name="$(fm_value "$f" name)"; [ -n "$name" ] || name="${base%.md}"
  name="${name%-neutral}"
  desc="$(fm_value "$f" description)"
  { emit_fm "$f" "$name" "$desc" tools model skills; body_of "$f"; } |
    write_generated ".claude/agents/$base"
  agent_count=$((agent_count + 1))
done

skill_count=0
for f in "$package_dir"/skills-neutral/*.md; do
  base="$(basename "$f")"
  [ "$base" = "README.md" ] && continue
  name="$(fm_value "$f" name)"; [ -n "$name" ] || name="${base%.md}"
  desc="$(fm_value "$f" description)"
  { emit_fm "$f" "$name" "$desc" context disable-model-invocation allowed-tools; body_of "$f"; } |
    write_generated ".claude/skills/$name/SKILL.md"
  body_of "$f" | write_generated "adapters/out/codex-prompts/$name.md"
  skill_count=$((skill_count + 1))
done

rule_count=0
if [ -d "$package_dir/rules-neutral" ]; then
  for f in "$package_dir"/rules-neutral/*.md; do
    [ -e "$f" ] || continue
    base="$(basename "$f")"
    [ "$base" = "README.md" ] && continue
    cat "$f" | write_generated ".claude/rules/$base"
    rule_count=$((rule_count + 1))
  done
fi

# --- Bloque multi-herramienta: reglas siempre activas -> adaptadores de reglas ---
BLOCK_BEGIN='<!-- BEGIN softlab:workflow (GENERADO desde rules-neutral/ por install/build-adapters.*; no editar a mano) -->'
BLOCK_END='<!-- END softlab:workflow -->'

has_paths() { # has_paths <file> -> 0 si el frontmatter declara paths:
  awk 'NR==1 && $0=="---" { fm=1; next } fm && $0=="---" { exit } fm && /^paths:/ { found=1 } END { exit !found }' "$1"
}

trim_blank() { # quita lineas vacias al inicio y al final (stdin -> stdout)
  awk 'NF || started { started=1; buf[++n]=$0 }
       END { last=n; while (last>0 && buf[last] ~ /^[[:space:]]*$/) last--; for (i=1;i<=last;i++) print buf[i] }'
}

block_file="$(mktemp)"
{
  printf '%s\n' "$BLOCK_BEGIN"
  first=1
  for f in $(ls "$package_dir"/rules-neutral/*.md 2>/dev/null | LC_ALL=C sort); do
    [ "$(basename "$f")" = "README.md" ] && continue
    has_paths "$f" && continue
    [ "$first" -eq 1 ] || printf '\n'
    body_of "$f" | trim_blank
    first=0
  done
  printf '%s\n' "$BLOCK_END"
} > "$block_file"

inject_block() { # inject_block <file> -> stdout con el bloque reemplazado o anexado
  if grep -q '^<!-- BEGIN softlab:workflow' "$1" && grep -q '^<!-- END softlab:workflow' "$1"; then
    awk -v bf="$block_file" '
      /^<!-- BEGIN softlab:workflow/ && !done { while ((getline l < bf) > 0) print l; skip=1; next }
      skip && /^<!-- END softlab:workflow/ { skip=0; done=1; next }
      !skip { print }' "$1"
  else
    cat "$1"
    if [ -s "$1" ] && [ -n "$(tail -c1 "$1")" ]; then printf '\n'; fi
    printf '\n'
    cat "$block_file"
  fi
}

block_targets="AGENTS.md GEMINI.md .github/copilot-instructions.md .cursorrules .windsurfrules .clinerules .continue/rules/softlab.md"
block_count=0
for rel in $block_targets; do
  src="$(target_path "$rel")"
  [ -f "$src" ] || continue
  merged="$(mktemp)"
  inject_block "$src" > "$merged"
  write_generated "$rel" < "$merged"
  rm -f "$merged"
  block_count=$((block_count + 1))
done

mdc_file="$(mktemp)"
{
  printf -- '---\n'
  printf 'description: Reglas de trabajo del Softlab (carriles, TDD, gobernanza). GENERADO desde rules-neutral/ por install/build-adapters.*; no editar a mano.\n'
  printf 'globs:\n'
  printf 'alwaysApply: true\n'
  printf -- '---\n\n'
  cat "$block_file"
} > "$mdc_file"
write_generated ".cursor/rules/softlab-workflow.mdc" < "$mdc_file"

# Producto instalado: los adaptadores de la raiz son copias. Se refrescan (y --check los
# verifica) solo si ya contienen el bloque; un AGENTS.md propio del producto no se toca.
if [ "$claude_root" != "$package_dir" ]; then
  for rel in $block_targets; do
    src="$claude_root/$rel"
    [ -f "$src" ] && grep -q '^<!-- BEGIN softlab:workflow' "$src" || continue
    merged="$(mktemp)"
    inject_block "$src" > "$merged"
    write_generated "@root/$rel" < "$merged"
    rm -f "$merged"
  done
  if [ -f "$claude_root/.cursor/rules/softlab-workflow.mdc" ]; then
    write_generated "@root/.cursor/rules/softlab-workflow.mdc" < "$mdc_file"
  fi
fi
rm -f "$block_file" "$mdc_file"

if [ "$check" -eq 0 ]; then
  echo "Agentes generados: $agent_count (.claude/agents)"
  echo "Skills generadas:  $skill_count (.claude/skills, adapters/out/codex-prompts)"
  echo "Rules generadas:   $rule_count (.claude/rules)"
  echo "Bloque softlab:workflow: $block_count adaptadores + .cursor/rules/softlab-workflow.mdc"
  echo "Codex: usa adapters/out/codex-prompts/*.md como prompts reutilizables."
  exit 0
fi

# --- Modo --check: compara lo recien generado (en temp) contra el repo ---
drift=0
norm() { tr -d '\r' < "$1"; }

while IFS= read -r rel; do
  repo_path="$(target_path "$rel")"
  if [ ! -f "$repo_path" ]; then
    echo "  - falta en el repo: $rel"; drift=1
  elif ! cmp -s <(norm "$out_root/$rel") <(norm "$repo_path"); then
    echo "  - desincronizado: $rel"; drift=1
  fi
done < "$generated_list"

# Huerfanos: generados en el repo sin fuente neutral.
orphan_check() { # orphan_check <rel>
  grep -Fxq -- "$1" "$generated_list" || { echo "  - huerfano (sin fuente neutral): $1"; drift=1; }
}
for d in .claude/agents .claude/rules adapters/out/codex-prompts; do
  dd="$(target_path "$d")"
  [ -d "$dd" ] || continue
  for f in "$dd"/*.md; do
    [ -e "$f" ] || continue
    orphan_check "$d/$(basename "$f")"
  done
done
if [ -d "$claude_root/.claude/skills" ]; then
  for sd in "$claude_root"/.claude/skills/*/; do
    [ -f "$sd/SKILL.md" ] || continue
    orphan_check ".claude/skills/$(basename "$sd")/SKILL.md"
  done
fi

if [ "$drift" -ne 0 ]; then
  echo "DRIFT: los adapters generados no coinciden con la fuente neutral (ver arriba)."
  echo "Corre install/build-adapters.sh (sin --check) y commitea el resultado."
  exit 1
fi
echo "OK: adapters sincronizados con la fuente neutral ($agent_count agentes, $skill_count skills, $rule_count rules, $block_count bloques multi-herramienta)."
