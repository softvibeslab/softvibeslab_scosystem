#!/usr/bin/env bash
set -uo pipefail

# Regresion del harness generico en Windows (Git Bash) y macOS:
#   1. Genericidad: ningun termino de proyectos concretos (lista en SHA-256 para no publicarla).
#   2. Skills: cada skill neutral se genera para Claude y Codex y sus rutas citadas existen.
#   3. Onboarding: start-onboarding.{sh,ps1} recomiendan rutas existentes y lo mismo.
#   4. OPEN_ME_FIRST.html y lanzadores de doble clic.
#   5. package-bundle.{sh,ps1}: bundle = archivos versionados, sha256 valido.
# Si PWSH apunta a PowerShell 7 (o pwsh esta en PATH), prueba tambien las versiones .ps1.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PWSH_BIN="${PWSH:-$(command -v pwsh || true)}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/softlab-harness-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

failures=0
fail() { echo "FALLO: $*" >&2; failures=$((failures + 1)); }
[ -n "$PWSH_BIN" ] || echo "AVISO: pwsh no disponible; se omiten las versiones .ps1 (define PWSH=<ruta>)."
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=1 ;; *) IS_WINDOWS=0 ;; esac

# Copia de trabajo con los archivos versionados (incluye cambios sin commit).
PKG="$TMP/pkg"
mkdir -p "$PKG"
(cd "$ROOT_DIR" && git ls-files -z | while IFS= read -r -d '' f; do
  [ -e "$f" ] || continue
  mkdir -p "$PKG/$(dirname "$f")" && cp -p "$f" "$PKG/$f"
done)

# --- 1. Genericidad ---
# SHA-256 de terminos en minusculas (productos, clientes, organizaciones, personas) que no
# deben aparecer en el harness. Para agregar uno: printf '%s' termino | shasum -a 256
cat > "$TMP/blocked.sha256" <<'HASHES'
  43c4da5a461f6cb2e2952f234eb857f6e3851901280e4904615ef0a02c415627
  321e3fc36acf4bbfbae28eef93b5a1ba795dabc7d128fb414c8e9f2bc91752a3
  313f56575953f8b69529609531537cc8330f84d59d0da1364e70b6eaf77f3897
  0cc80ddcd10d6f1afd918ca67a8e4061667e22a15edb93eb1c1f932871efb99e
  4acea3fb8400ba1e193bfe825fa444553b63a90156743aa7b45eebba5315963d
  597cc0ad45df55a1edf212aab5b7d3db114be4768030f64cc1792be03d031165
  2f30c9dd9bde2fa40aeac178fafb7203a6c5d5772e14c520f84ff9cf2b0d70dc
  6f6809580e9bfc52f23041f1c526ca21d77fa652855754f811e888b00522beb8
  1927548344e279d39a55484c4c0568f545370dc6225f1043f6e5b8c01dd61115
  76f91961971a4c9d2b05ec04d950b594d083d3f672abd11d0d14393ae6cdfe2e
  4ee57ef367db37244e21f57e615b395a9652b810b7c1e3758e23d7f0be45cee7
  28d8f12ff01456f2da44179050018f4c7c10ddaa1e96632474bfa0816cb6c88c
  730bb8bd76bf5c5b72a051646c1b3a69fdb5dfa033b0813698b26a550035864b
  a00fa87781eba09d098966668a2c710116254587b953b71af3aa77bc02f993c5
  22b9c5ff740a8368393c4fa9b7adc7623930bda5f5ded9b6c9f53634dd27f029
  9377b038eaec24cab37359e550d2f410c0623949264413b30770df83f6fd5164
HASHES
(cd "$PKG" && git -C "$ROOT_DIR" ls-files | grep -vE '\.(png|jpg|jpeg|gif|pdf|zip)$') > "$TMP/files.txt"
(cd "$PKG" && perl -MDigest::SHA=sha256_hex -e '
  open my $h, "<", shift or die; my %blocked = map { s/\s+//gr => 1 } grep { /\S/ } <$h>;
  open my $l, "<", shift or die; my $hits = 0;
  while (my $f = <$l>) {
    chomp $f; open my $fh, "<", $f or next;
    while (my $line = <$fh>) {
      for my $w ($line =~ /[A-Za-z][A-Za-z0-9]{2,}/g) {
        next unless $blocked{sha256_hex(lc $w)};
        print "$f:$.: termino de proyecto concreto\n"; $hits++;
      }
    }
  }
  exit($hits ? 1 : 0);
' "$TMP/blocked.sha256" "$TMP/files.txt") > "$TMP/generic.txt" 2>&1 \
  || fail "contenido especifico de proyectos: $(head -5 "$TMP/generic.txt" | tr '\n' ' ')"

# --- 2. Skills neutrales ---
for src in "$PKG"/skills-neutral/*.md; do
  name="$(basename "$src" .md)"
  [ "$name" = "README" ] && continue
  [ -f "$PKG/.claude/skills/$name/SKILL.md" ] || fail "skill $name sin .claude/skills/$name/SKILL.md"
  [ -f "$PKG/adapters/out/codex-prompts/$name.md" ] || fail "skill $name sin prompt de Codex"
  grep -q "^name: $name$" "$src" || fail "skill $name: frontmatter name no coincide"
  grep -q '^description: .\{40,\}' "$src" || fail "skill $name: description ausente o demasiado corta"
  for ref in $(grep -o '`[a-z][a-z0-9-]*/[A-Za-z0-9_./*-]*`' "$src" | tr -d '`' | sort -u); do
    case "$ref" in
      templates/*|rules-neutral/*|core/*|docs/*|agents-neutral/*|skills-neutral/*|adapters/out/*|install/*) ;;
      *) continue ;;
    esac
    if ! ls -d "$PKG"/$ref > /dev/null 2>&1; then fail "skill $name cita una ruta inexistente: $ref"; fi
  done
  for agent in $(grep -o 'agentes\? `[a-z-]*`\( o `[a-z-]*`\)\?' "$src" | grep -o '`[a-z-]*`' | tr -d '`'); do
    [ -f "$PKG/agents-neutral/$agent.md" ] || fail "skill $name cita un agente inexistente: $agent"
  done
done
for name in enrich estimate test-plan qa-validate ui-from-design document; do
  [ -f "$PKG/skills-neutral/$name.md" ] || fail "falta la skill del harness: $name"
done

# --- 3. Onboarding CLI: todas las areas x IDEs ---
read_first() { sed -n 's/.*"read_first": *"\([^"]*\)".*/\1/p' "$1/onboarding/generated/profile.local.json"; }
# Ruta nativa para PowerShell: Git Bash traduce rutas sueltas (-File), no las que van dentro
# del texto de -Command.
winpath() { if command -v cygpath > /dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
for area in 1 2 3 4 5 6 7 8 9 10 11 12; do
  for ide in 1 4 7 14; do
    printf '%s\n%s\n' "$area" "$ide" | bash "$PKG/install/start-onboarding.sh" > /dev/null 2>&1 \
      || fail "start-onboarding.sh area=$area ide=$ide fallo"
    sh_rf="$(read_first "$PKG")"
    for f in $sh_rf; do [ -e "$PKG/$f" ] || fail "start-onboarding.sh area=$area recomienda ruta inexistente: $f"; done
    if [ -n "$PWSH_BIN" ] && [ "$ide" = 1 ]; then
      printf '%s\n%s\n' "$area" "$ide" | "$PWSH_BIN" -NoProfile -File "$PKG/install/start-onboarding.ps1" > /dev/null 2>&1 \
        || fail "start-onboarding.ps1 area=$area fallo"
      ps_rf="$("$PWSH_BIN" -NoProfile -Command "(Get-Content -Raw '$(winpath "$PKG/onboarding/generated/profile.local.json")' | ConvertFrom-Json).read_first" | tr -d '\r')"
      [ "$sh_rf" = "$ps_rf" ] || fail "paridad onboarding area=$area: sh='$sh_rf' ps1='$ps_rf'"
    fi
  done
done

# --- 4. OPEN_ME_FIRST.html y lanzadores ---
grep -o "read: '[^']*'" "$PKG/OPEN_ME_FIRST.html" | sed "s/read: '//; s/'$//" | tr ',' '\n' | sed 's/^ *//' |
  sed 's/ *(.*)$//' | sort -u | while read -r f; do
    [ -z "$f" ] || [ -e "$PKG/$f" ] || echo "$f"
  done > "$TMP/missing-html.txt"
[ ! -s "$TMP/missing-html.txt" ] || fail "OPEN_ME_FIRST.html recomienda rutas inexistentes: $(tr '\n' ' ' < "$TMP/missing-html.txt")"
[ "$IS_WINDOWS" = 1 ] || [ -x "$PKG/OPEN_ONBOARDING.command" ] || fail "OPEN_ONBOARDING.command sin permiso de ejecucion"
grep -q 'OPEN_ME_FIRST.html' "$PKG/OPEN_ONBOARDING.cmd" || fail "OPEN_ONBOARDING.cmd no abre OPEN_ME_FIRST.html"
[ "$(cd "$ROOT_DIR" && git check-attr eol -- OPEN_ONBOARDING.cmd | awk '{print $NF}')" = "crlf" ] \
  || fail "OPEN_ONBOARDING.cmd debe salir con CRLF (.gitattributes)"

# --- 5. Bundle del harness ---
REPO="$TMP/repo"
cp -R "$PKG" "$REPO" && rm -rf "$REPO/onboarding/generated"
(cd "$REPO" && git init -q && git add -A && git -c user.name=t -c user.email=t@example.invalid commit -qm bundle) \
  || fail "no se pudo preparar el repo temporal"
BUNDLE=softlab-bundle-2026-01-01
zip_list() {
  if command -v unzip > /dev/null 2>&1; then unzip -Z1 "$1"
  else "$PWSH_BIN" -NoProfile -Command "Add-Type -AssemblyName System.IO.Compression.FileSystem; [IO.Compression.ZipFile]::OpenRead('$1').Entries | ForEach-Object { \$_.FullName }" | tr -d '\r'
  fi
}
sha_ok() {
  local want got
  want="$(awk '{print $1}' "$1.sha256")"
  if command -v shasum > /dev/null 2>&1; then got="$(shasum -a 256 "$1" | awk '{print $1}')"
  else got="$(sha256sum "$1" | awk '{print $1}')"; fi
  [ -n "$want" ] && [ "$want" = "$got" ]
}
check_bundle() {
  local label="$1" zip="$REPO/dist/$BUNDLE.zip" listed tracked
  [ -f "$zip" ] || { fail "$label: no genero el zip"; return; }
  sha_ok "$zip" || fail "$label: sha256 no coincide"
  listed="$(zip_list "$zip" | grep -v '/$' | sed "s|^$BUNDLE/||" | sort)"
  tracked="$(cd "$REPO" && git ls-files | sort)"
  [ "$listed" = "$tracked" ] || fail "$label: el zip no coincide con los archivos versionados"
  [ ! -d "$REPO/dist/$BUNDLE" ] || fail "$label: dejo el staging en dist/"
}
# La version .sh es para macOS/Linux (usa unzip); en Windows se usa la .ps1.
if command -v unzip > /dev/null 2>&1; then
  bash "$REPO/install/package-bundle.sh" 2026-01-01 > "$TMP/bundle-sh.log" 2>&1 || fail "package-bundle.sh fallo: $(tail -5 "$TMP/bundle-sh.log")"
  check_bundle "bundle.sh"
  bash "$REPO/install/package-bundle.sh" '../x' > /dev/null 2>&1 && fail "bundle.sh acepto una fecha insegura"
else
  echo "AVISO: unzip no disponible; se omite package-bundle.sh (en Windows se usa la .ps1)."
fi
if [ -n "$PWSH_BIN" ]; then
  rm -rf "$REPO/dist"
  "$PWSH_BIN" -NoProfile -File "$REPO/install/package-bundle.ps1" -DateStamp 2026-01-01 > "$TMP/bundle-ps.log" 2>&1 \
    || fail "package-bundle.ps1 fallo: $(tail -5 "$TMP/bundle-ps.log")"
  check_bundle "bundle.ps1"
fi

if [ "$failures" -ne 0 ]; then
  echo "RESULTADO: $failures fallo(s) en el harness." >&2
  exit 1
fi
echo "OK: harness generico - genericidad, skills, onboarding, OPEN_ME_FIRST, lanzadores y bundle."
