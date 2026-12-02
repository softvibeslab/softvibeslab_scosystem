#!/usr/bin/env bash
set -uo pipefail

# Regresion de la integracion con Hermes, sin red, contra un Hermes simulado
# (tests/hermes/mock-hermes.pl): setup-hermes, hermes-enrich y configure-knowledge en bash
# y, si PWSH apunta a PowerShell 7 (o pwsh esta en PATH), en PowerShell con paridad.
# HERMES_LIVE=1 agrega una verificacion contra el Hermes real configurado (solo /health).

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
HERE="$ROOT_DIR/tests/hermes"
PWSH_BIN="${PWSH:-$(command -v pwsh || true)}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/softlab-hermes-test.XXXXXX")"
MOCK_PID=""
cleanup() { if [ -n "$MOCK_PID" ]; then kill "$MOCK_PID" 2>/dev/null; wait "$MOCK_PID" 2>/dev/null; fi; rm -rf "$TMP"; }
trap cleanup EXIT
failures=0
fail() { echo "FALLO: $*" >&2; failures=$((failures + 1)); }
[ -n "$PWSH_BIN" ] || echo "AVISO: pwsh no disponible; se omiten las versiones .ps1 (define PWSH=<ruta>)."
winpath() { if command -v cygpath > /dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
canon() { perl -MJSON::PP -e 'local $/; print JSON::PP->new->canonical->encode(JSON::PP->new->decode(<STDIN>))'; }

TOKEN="tok_test_Zq9Xw8Vt7Us6Rp5Q"
SH_ENROLL="$ROOT_DIR/install/hermes-enrich.sh"
PS_ENROLL="$ROOT_DIR/install/hermes-enrich.ps1"
unset HERMES_URL HERMES_BRIDGE_TOKEN HERMES_TOKEN HERMES_TIMEOUT

# --- Hermes simulado ---
perl "$HERE/mock-hermes.pl" "$TMP/port" "$HERE/fixtures" "$TOKEN" "$TMP/last-request.json" &
MOCK_PID=$!
for _ in $(seq 1 50); do [ -s "$TMP/port" ] && break; sleep 0.1; done
[ -s "$TMP/port" ] || { echo "FALLO: el Hermes simulado no arranco" >&2; exit 1; }
URL="http://127.0.0.1:$(cat "$TMP/port")"

# --- 1. Sin configuracion: error claro (codigo 3) ---
HERMES_ENV_FILE="$TMP/no-existe.env" bash "$SH_ENROLL" --check > "$TMP/o" 2>&1; rc=$?
[ "$rc" -eq 3 ] || fail "hermes-enrich.sh --check sin configuracion: rc=$rc, esperado 3"
grep -q 'setup-hermes' "$TMP/o" || fail "sin configuracion no indica como configurarla"

# --- 2. setup-hermes no interactivo: archivo privado, token por stdin, nunca impreso ---
ENVF="$TMP/home/.softlab/hermes.env"
printf '%s\n' "$TOKEN" | HERMES_ENV_FILE="$ENVF" bash "$ROOT_DIR/install/setup-hermes.sh" --url "$URL/" --token-stdin > "$TMP/setup.log" 2>&1 ||
  fail "setup-hermes.sh fallo: $(tail -3 "$TMP/setup.log")"
[ -f "$ENVF" ] || fail "setup-hermes.sh no creo el archivo de configuracion"
grep -q "^HERMES_URL=$URL$" "$ENVF" || fail "setup-hermes.sh no guardo la URL normalizada (sin / final)"
grep -q "^HERMES_BRIDGE_TOKEN=$TOKEN$" "$ENVF" || fail "setup-hermes.sh no guardo el token"
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) ;; *)
  [ "$(ls -l "$ENVF" | cut -c1-10)" = "-rw-------" ] || fail "el archivo de configuracion no tiene permisos 600" ;;
esac
grep -q 'health ok' "$TMP/setup.log" || fail "setup-hermes.sh no verifico la conexion al terminar"
printf 'x\n' | HERMES_ENV_FILE="$ENVF" bash "$ROOT_DIR/install/setup-hermes.sh" --url "http://inseguro.example" --token-stdin --no-check > /dev/null 2>&1 &&
  fail "setup-hermes.sh acepto una URL sin https"
printf 'con espacio\n' | HERMES_ENV_FILE="$TMP/x.env" bash "$ROOT_DIR/install/setup-hermes.sh" --url "$URL" --token-stdin --no-check > /dev/null 2>&1 &&
  fail "setup-hermes.sh acepto un token con espacios"
export HERMES_ENV_FILE="$ENVF"

# run_enrich <impl> <request-id> <out> [args...] -> rc en $rc, salida en $TMP/run.log
run_enrich() {
  local impl="$1" rid="$2" out="$3"; shift 3
  if [ "$impl" = sh ]; then
    bash "$SH_ENROLL" --title "Recuperar contrasena" --description "Prueba sin datos reales" \
      --repo repositorio-ejemplo --branch main --stage CP0 --request-id "$rid" --out "$out" "$@" > "$TMP/run.log" 2>&1
  else
    HERMES_ENV_FILE="$(winpath "$ENVF")" "$PWSH_BIN" -NoProfile -File "$PS_ENROLL" -Title "Recuperar contrasena" \
      -Description "Prueba sin datos reales" -Repo repositorio-ejemplo -Branch main -Stage CP0 -RequestId "$rid" \
      -Out "$(winpath "$out")" "$@" > "$TMP/run.log" 2>&1
  fi
  rc=$?
}

IMPLS="sh"; [ -n "$PWSH_BIN" ] && IMPLS="sh ps1"
for impl in $IMPLS; do
  # --- 3. Check ---
  if [ "$impl" = sh ]; then bash "$SH_ENROLL" --check > "$TMP/run.log" 2>&1; rc=$?
  else HERMES_ENV_FILE="$(winpath "$ENVF")" "$PWSH_BIN" -NoProfile -File "$PS_ENROLL" -Check > "$TMP/run.log" 2>&1; rc=$?; fi
  [ "$rc" -eq 0 ] || fail "[$impl] --check contra el Hermes simulado: rc=$rc $(tail -2 "$TMP/run.log")"

  # --- 4. Respuesta con evidence como objeto ---
  run_enrich "$impl" "rid-dict" "$TMP/$impl-dict.json"
  [ "$rc" -eq 0 ] || fail "[$impl] enriquecimiento: rc=$rc $(tail -3 "$TMP/run.log")"
  cmp -s "$TMP/$impl-dict.json" "$HERE/fixtures/response-dict.json" || fail "[$impl] no guardo la respuesta integra"
  grep -q 'fuentes declaradas por Hermes: 2' "$TMP/run.log" || fail "[$impl] no resumio las fuentes de evidence.sources"
  grep -q 'limitaciones declaradas: 1' "$TMP/run.log" || fail "[$impl] no resumio evidence.limitations"
  canon < "$TMP/last-request.json" > "$TMP/$impl-req.json"
  grep -q '"repo_candidates":\["repositorio-ejemplo"\]' "$TMP/$impl-req.json" || fail "[$impl] el request no lleva repo_candidates"
  grep -q '"mode":"draft_only"' "$TMP/$impl-req.json" || fail "[$impl] el request no usa mode draft_only"
  grep -q '"constraints":\[' "$TMP/$impl-req.json" || fail "[$impl] el request no lleva constraints"

  # --- 5. Respuesta con evidence como lista y limitations arriba ---
  run_enrich "$impl" "rid-list" "$TMP/$impl-list.json"
  [ "$rc" -eq 0 ] || fail "[$impl] respuesta forma lista: rc=$rc"
  grep -q 'fuentes declaradas por Hermes: 2' "$TMP/run.log" || fail "[$impl] no resumio evidence en forma de lista"
  grep -q 'limitaciones declaradas: 1' "$TMP/run.log" || fail "[$impl] no resumio limitations de primer nivel"

  # --- 6. Respuesta con repos (sources_used, textos con estado) ---
  run_enrich "$impl" "rid-repo" "$TMP/$impl-repo.json"
  [ "$rc" -eq 0 ] || fail "[$impl] respuesta forma repos: rc=$rc"
  grep -q 'fuentes declaradas por Hermes: 3' "$TMP/run.log" || fail "[$impl] no resumio sources_used"
  grep -q 'confianza: medium' "$TMP/run.log" || fail "[$impl] no mostro la confianza declarada"

  # --- 6b. Respaldo: JSON real dentro de markdown_summary ---
  run_enrich "$impl" "rid-fallback" "$TMP/$impl-fb.json"
  [ "$rc" -eq 0 ] || fail "[$impl] respuesta de respaldo: rc=$rc"
  [ -f "$TMP/$impl-fb.extracted.json" ] || fail "[$impl] no extrajo el JSON de markdown_summary"
  grep -q 'fixture-fallback' "$TMP/$impl-fb.extracted.json" 2>/dev/null || fail "[$impl] el JSON extraido no es el interno"
  grep -q 'fuentes declaradas por Hermes: 2' "$TMP/run.log" || fail "[$impl] el resumen no uso el contenido extraido"
  cmp -s "$TMP/$impl-fb.json" "$HERE/fixtures/response-fallback.json" || fail "[$impl] no conservo la respuesta original"

  # --- 7. Token invalido (4), timeout (5), respuesta no JSON (7) ---
  HERMES_BRIDGE_TOKEN="otro-token" run_enrich "$impl" "rid-auth" "$TMP/$impl-auth.json"
  [ "$rc" -eq 4 ] || fail "[$impl] token invalido: rc=$rc, esperado 4"
  [ ! -e "$TMP/$impl-auth.json" ] || fail "[$impl] guardo respuesta con token invalido"
  HERMES_TIMEOUT=1 run_enrich "$impl" "rid-slow" "$TMP/$impl-slow.json"
  [ "$rc" -eq 5 ] || fail "[$impl] timeout: rc=$rc, esperado 5"
  run_enrich "$impl" "rid-badjson" "$TMP/$impl-bad.json"
  [ "$rc" -eq 7 ] || fail "[$impl] respuesta no JSON: rc=$rc, esperado 7"
  [ ! -e "$TMP/$impl-bad.json" ] || fail "[$impl] guardo una respuesta no JSON"

  # --- 8. Variables de entorno sin archivo ---
  if [ "$impl" = sh ]; then
    HERMES_ENV_FILE="$TMP/no-existe.env" HERMES_URL="$URL" HERMES_BRIDGE_TOKEN="$TOKEN" run_enrich sh "rid-env" "$TMP/sh-env.json"
  else
    HERMES_URL="$URL" HERMES_BRIDGE_TOKEN="$TOKEN" HERMES_ENV_FILE="$(winpath "$TMP/no-existe.env")" "$PWSH_BIN" -NoProfile -File "$PS_ENROLL" \
      -Title t -Description d -RequestId rid-env -Out "$(winpath "$TMP/ps1-env.json")" > "$TMP/run.log" 2>&1; rc=$?
  fi
  [ "$rc" -eq 0 ] || fail "[$impl] configuracion por variables de entorno: rc=$rc"
done

# --- 9. Paridad del request bash/PowerShell ---
if [ -n "$PWSH_BIN" ]; then
  [ "$(cat "$TMP/sh-req.json")" = "$(cat "$TMP/ps1-req.json")" ] || fail "bash y PowerShell envian requests distintos"
fi

# --- 10. El token nunca aparece en salidas ni en el request ---
if grep -rl -- "$TOKEN" "$TMP"/*.log "$TMP"/*-req.json "$TMP/last-request.json" 2>/dev/null | grep -q .; then
  fail "el token aparecio en una salida o en el body del request"
fi

# --- 11. configure-knowledge: bloque sin secretos, idempotente, paridad ---
PRO="$TMP/profile.local.yml"
cp "$ROOT_DIR/team-bootstrap/project-profile.local.example.yml" "$PRO"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$PRO" --hermes --context workspace+hermes --client Demo < /dev/null > /dev/null 2>&1 ||
  fail "configure-knowledge.sh --hermes fallo"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$PRO" --hermes --context workspace+hermes --client Demo < /dev/null > /dev/null 2>&1
[ "$(grep -c '^knowledge:' "$PRO")" -eq 1 ] || fail "configure-knowledge duplico el bloque knowledge"
grep -q '^  hermes: enabled' "$PRO" || fail "configure-knowledge no habilito Hermes"
grep -q '^  default_context: workspace+hermes' "$PRO" || fail "configure-knowledge no guardo el contexto"
grep -q -- "$TOKEN" "$PRO" && fail "configure-knowledge escribio el token en el perfil"
grep -q '^active_layers:' "$PRO" || fail "configure-knowledge borro otras claves del perfil"
NOK="$TMP/no-knowledge.yml"; grep -v -e '^knowledge:' -e '^  hermes:' -e '^  default_context:' -e '^  client:' -e '^  project:' "$PRO" > "$NOK"
before="$(cksum < "$NOK")"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$NOK" --no-hermes < /dev/null > /dev/null 2>&1
[ "$before" = "$(cksum < "$NOK")" ] || fail "configure-knowledge --no-hermes modifico un perfil sin bloque knowledge"
before="$(cksum < "$PRO")"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$PRO" --hermes --context workspace+hermes --client Demo < /dev/null > /dev/null 2>&1
[ "$before" = "$(cksum < "$PRO")" ] || fail "configure-knowledge reescribio un perfil sin cambios"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$PRO" --hermes --context invalido < /dev/null > /dev/null 2>&1 &&
  fail "configure-knowledge acepto un contexto invalido"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$PRO" < /dev/null > /dev/null 2>&1
grep -q '^  hermes: enabled' "$PRO" || fail "configure-knowledge sin flags en modo no interactivo cambio el perfil"
bash "$ROOT_DIR/install/configure-knowledge.sh" "$PRO" --no-hermes < /dev/null > /dev/null 2>&1
grep -q '^  hermes: disabled' "$PRO" || fail "configure-knowledge --no-hermes no deshabilito Hermes"
if [ -n "$PWSH_BIN" ]; then
  cp "$ROOT_DIR/team-bootstrap/project-profile.local.example.yml" "$TMP/a.yml"
  cp "$ROOT_DIR/team-bootstrap/project-profile.local.example.yml" "$TMP/b.yml"
  bash "$ROOT_DIR/install/configure-knowledge.sh" "$TMP/a.yml" --hermes --context ask --project Demo < /dev/null > /dev/null 2>&1
  "$PWSH_BIN" -NoProfile -File "$ROOT_DIR/install/configure-knowledge.ps1" -ProfileFile "$(winpath "$TMP/b.yml")" -Hermes -Context ask -Project Demo < /dev/null > /dev/null 2>&1
  [ "$(tr -d '\r' < "$TMP/a.yml")" = "$(tr -d '\r' < "$TMP/b.yml")" ] || fail "configure-knowledge bash y PowerShell escriben perfiles distintos"
  printf '%s\n' "$TOKEN" | HERMES_ENV_FILE="$(winpath "$TMP/ps.env")" "$PWSH_BIN" -NoProfile -File "$ROOT_DIR/install/setup-hermes.ps1" \
    -Url "$URL" -TokenFromStdin > "$TMP/setup-ps.log" 2>&1 || fail "setup-hermes.ps1 fallo: $(tail -3 "$TMP/setup-ps.log")"
  [ "$(grep -v '^#' "$TMP/ps.env" | tr -d '\r')" = "$(grep -v '^#' "$ENVF")" ] || fail "setup-hermes bash y PowerShell guardan configuraciones distintas"
  grep -q -- "$TOKEN" "$TMP/setup-ps.log" && fail "setup-hermes.ps1 imprimio el token"
fi

# --- 12. Instalador: --hermes / --no-hermes sin preguntar; scripts copiados al producto ---
PROD="$TMP/product"
mkdir -p "$PROD" && git -C "$PROD" init -q
bash "$ROOT_DIR/install/install-into-project.sh" "$PROD" --hermes --hermes-context workspace+hermes < /dev/null > "$TMP/inst.log" 2>&1 ||
  fail "install-into-project --hermes fallo: $(tail -3 "$TMP/inst.log")"
PP="$PROD/.softlab/team-bootstrap/project-profile.local.yml"
grep -q '^  hermes: enabled' "$PP" || fail "install --hermes no habilito Hermes en el perfil local"
grep -q '^  default_context: workspace+hermes' "$PP" || fail "install --hermes-context no se aplico"
for s in hermes-enrich setup-hermes configure-knowledge; do
  [ -f "$PROD/.softlab/install/$s.sh" ] && [ -f "$PROD/.softlab/install/$s.ps1" ] || fail "el instalador no copio $s.{sh,ps1}"
done
grep -rq -- "$TOKEN" "$PROD" && fail "el instalador escribio el token dentro del repo de producto"
bash "$ROOT_DIR/install/install-into-project.sh" "$PROD" --no-hermes < /dev/null > /dev/null 2>&1
grep -q '^  hermes: disabled' "$PP" || fail "reinstalar con --no-hermes no deshabilito Hermes"
[ "$(grep -c '^knowledge:' "$PP")" -eq 1 ] || fail "reinstalar duplico el bloque knowledge"

# --- 12b. El agente ofrece conectar Hermes cuando no esta configurado ---
# /enrich (y cualquier pregunta por Hermes) debe preguntar si se quiere usar, pedir URL y
# token y guardarlos con setup-hermes por stdin, sin repetirlos ni escribirlos en el repo.
SKILL="$ROOT_DIR/.claude/skills/enrich/SKILL.md"
grep -q 'Conectar Hermes' "$SKILL" || fail "/enrich no tiene el paso para conectar Hermes cuando falta configuracion"
grep -q 'Quieres usar Hermes' "$SKILL" || fail "/enrich no pregunta si se quiere usar Hermes"
grep -q -- 'setup-hermes.sh --url' "$SKILL" && grep -q -- '--token-stdin' "$SKILL" ||
  fail "/enrich no guarda el token con setup-hermes.sh --url ... --token-stdin"
grep -q -- '-TokenFromStdin' "$SKILL" || fail "/enrich no indica la variante Windows (-TokenFromStdin)"
grep -q 'configure-knowledge' "$SKILL" || fail "/enrich no habilita Hermes en el perfil tras conectarlo"
grep -qi 'nunca repitas el token' "$SKILL" || fail "/enrich no prohibe repetir el token"
for f in AGENTS.md CLAUDE.md; do
  grep -q 'Conectar Hermes' "$ROOT_DIR/$f" || fail "$f no indica el flujo para conectar Hermes cuando alguien lo pide"
done
grep -q '## Conectar desde el agente' "$ROOT_DIR/docs/hermes-integration.md" ||
  fail "docs/hermes-integration.md no documenta la conexion desde el agente"

# --- 13. Opcional: Hermes real ---
if [ "${HERMES_LIVE:-0}" = "1" ]; then
  HERMES_ENV_FILE="${HERMES_LIVE_ENV_FILE:-$HOME/.softlab/hermes.env}" bash "$SH_ENROLL" --check || fail "Hermes real no responde con la configuracion local"
fi

if [ "$failures" -ne 0 ]; then
  echo "RESULTADO: $failures fallo(s) en la integracion con Hermes." >&2
  exit 1
fi
echo "OK: integracion Hermes ($IMPLS) - setup, check, enriquecimiento, errores, paridad y perfil."
