#!/usr/bin/env bash
set -uo pipefail

# Regresion del gate "historia lista antes de desarrollo" (rules-neutral/workflow-ready.md):
#   - install/verify-story.{sh,ps1}: cada regla del gate tiene un caso que la rompe, y bash y
#     PowerShell reportan exactamente los mismos huecos.
#   - verify-governance --strict exige historia LISTA citada en **Historia:** (o excepcion).
#   - scaffold-feature --story / -Story crea el expediente igual en ambos shells.
# Si PWSH apunta a PowerShell 7 (o pwsh esta en PATH), prueba tambien las versiones .ps1.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PWSH_BIN="${PWSH:-$(command -v pwsh || true)}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/softlab-story-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
failures=0
fail() { echo "FALLO: $*" >&2; failures=$((failures + 1)); }
[ -n "$PWSH_BIN" ] || echo "AVISO: pwsh no disponible; se omite la paridad con verify-story.ps1 (define PWSH=<ruta>)."

VS="$ROOT_DIR/install/verify-story.sh"
VSP="$ROOT_DIR/install/verify-story.ps1"
READY="$ROOT_DIR/examples/ftd-fix-discount-rounding/historia.md"

faltas() { grep '^FALTA:' | tr -d '\r' | LC_ALL=C sort; }

# check_story <descripcion> <archivo> <0|1 esperado> [texto esperado en FALTA]
check_story() {
  local desc="$1" file="$2" want="$3" needle="${4:-}" rc out ps_out ps_rc
  out="$(bash "$VS" "$file" 2>&1)"; rc=$?
  [ "$rc" -eq "$want" ] || fail "verify-story.sh [$desc]: rc=$rc, esperado $want. $(printf '%s' "$out" | grep FALTA | head -3 | tr '\n' ' ')"
  if [ -n "$needle" ] && ! printf '%s' "$out" | grep '^FALTA:' | grep -q -- "$needle"; then
    fail "verify-story.sh [$desc]: no reporto '$needle'"
  fi
  if [ -n "$PWSH_BIN" ]; then
    ps_out="$("$PWSH_BIN" -NoProfile -File "$VSP" -StoryFile "$file" 2>&1)"; ps_rc=$?
    [ "$ps_rc" -eq "$want" ] || fail "verify-story.ps1 [$desc]: rc=$ps_rc, esperado $want"
    [ "$(printf '%s\n' "$out" | faltas)" = "$(printf '%s\n' "$ps_out" | faltas)" ] ||
      fail "paridad verify-story [$desc]: bash y PowerShell reportan huecos distintos"
  fi
}

# mutate <nombre> <expresion perl>: copia la historia LISTA y aplica la mutacion.
mutate() {
  local f="$TMP/$1.md"
  perl -pe "$2" "$READY" > "$f"
  cmp -s "$f" "$READY" && fail "la mutacion '$1' no cambio nada (revisa el patron)"
  printf '%s' "$f"
}

# --- 1. Casos base ---
check_story "historia de ejemplo aprobada" "$READY" 0
check_story "plantilla sin llenar" "$ROOT_DIR/templates/story-enrichment-template.md" 1 "placeholder"
bash "$VS" "$TMP/no-existe.md" >/dev/null 2>&1; [ $? -eq 2 ] || fail "verify-story.sh no devolvio 2 con un archivo inexistente"

# --- 2. Cada regla del gate tiene un caso que la rompe ---
check_story "readiness en revision" "$(mutate readiness 's/^\*\*Readiness:\*\* LISTA/**Readiness:** EN REVISION/')" 1 "Readiness"
check_story "diseno no existe" "$(mutate design 's/^\*\*Estado del diseno:\*\* No aplica/**Estado del diseno:** No existe/')" 1 "Estado del diseno"
check_story "AC pendiente" "$(mutate ac-pend 's/^(\| AC-02 \|.*)\| Aceptado \|/$1| Pendiente |/')" 1 "criterio AC-02"
check_story "AC sin escenario" "$(mutate ac-gap 's/^(\| ESC-03 \|.*)\| Aceptado \|$/$1| Descartado |/')" 1 "AC-04 sin escenario"
check_story "escenario pendiente" "$(mutate esc-pend 's/^(\| ESC-04 \|.*)\| Aceptado \|$/$1| Ajustar |/')" 1 "escenario ESC-04"
check_story "escenario con datos inexistentes" "$(mutate esc-ds 's/^(\| ESC-02 \|.*)\| DS-01 \|/$1| DS-09 |/')" 1 "DS-09, que no existe"
check_story "escenario cita AC inexistente" "$(mutate esc-ac 's/^\| ESC-02 \| AC-02 \|/| ESC-02 | AC-02, AC-77 |/')" 1 "AC-77, que no existe"
check_story "datos sin validar" "$(mutate ds-val 's/^(\| DS-02 \|.*)\| Si \|/$1| Pendiente |/')" 1 "datos DS-02"
check_story "pregunta bloqueante abierta" "$(mutate q-open 's/^(\| Q-01 \|.*)\| Respondida \|$/$1| Abierta |/')" 1 "Q-01"
check_story "decision pendiente" "$(mutate decision 's/^\*\*Decision del PO:\*\* Aprobada/**Decision del PO:** Pendiente/')" 1 "Decision del PO"
check_story "sin fecha de aprobacion" "$(mutate fecha 's/^(\*\*Fecha de aprobacion:\*\*).*/$1 /')" 1 "fecha de aprobacion"
check_story "sin evidencia de aprobacion" "$(mutate evid 's/^(\*\*Evidencia de aprobacion \(cita y canal\):\*\*).*/$1 -/')" 1 "evidencia de aprobacion"
check_story "sin aprobador" "$(mutate approver 's/^(\*\*Aprobado por \(nombre y rol\):\*\*).*/$1 /')" 1 "quien aprobo"
check_story "placeholder olvidado" "$(mutate ph 's/^(- \*\*Problema actual:\*\*).*/$1 `<pendiente>`/')" 1 "placeholder"

# --- 3. Lo que NO debe romper el gate ---
check_story "mapa de cobertura no es fuente" "$(mutate cov 's/^\| AC-01 \| ESC-01, ESC-04 \| DS-01 \| cubierto \|/| AC-01 | ESC-01, ESC-04 | DS-01 | revisar |/')" 0
check_story "pregunta no bloqueante abierta" "$(mutate q-nb 's/^(\| Q-03 \|.*)\| Diferida \|$/$1| Abierta |/')" 0
check_story "AC descartado sin escenario" "$READY" 0
perl -pe 's/\n/\r\n/' "$READY" > "$TMP/crlf.md"
check_story "fin de linea CRLF (Windows)" "$TMP/crlf.md" 0

# --- 4. verify-governance --strict exige historia LISTA ---
PKG="$TMP/pkg"
mkdir -p "$PKG"
(cd "$ROOT_DIR" && git ls-files -z | while IFS= read -r -d '' f; do
  [ -e "$f" ] || continue
  mkdir -p "$PKG/$(dirname "$f")" && cp -p "$f" "$PKG/$f"
done)
VG="$PKG/install/verify-governance.sh"
EX="$PKG/examples/ftd-fix-discount-rounding"
gov() { bash "$VG" "$PKG" --feature "$1" --strict 2>&1; }
gov "$EX" > "$TMP/g.log" || fail "--strict rechazo el FTD de ejemplo con historia LISTA: $(grep -i historia "$TMP/g.log" | head -3)"

cp -R "$EX" "$TMP/ftd-not-ready"
perl -pi -e 's/^\*\*Decision del PO:\*\* Aprobada/**Decision del PO:** Pendiente/' "$TMP/ftd-not-ready/historia.md"
out="$(gov "$TMP/ftd-not-ready")" && fail "--strict acepto un FTD cuya historia no esta LISTA"
printf '%s' "$out" | grep -q 'no esta LISTA' || fail "--strict no explico que la historia no esta LISTA"
printf '%s' "$out" | grep -q 'Decision del PO' || fail "--strict no listo el pendiente de la historia"

# FTD: la historia es opcional (solicitud rapida); si se cita, debe existir y estar LISTA.
cp -R "$EX" "$TMP/ftd-no-ref"
perl -pi -e 's/^\*\*Historia:\*\*.*\n//' "$TMP/ftd-no-ref/ftd.md"
rm -f "$TMP/ftd-no-ref/historia.md"
gov "$TMP/ftd-no-ref" > "$TMP/g.log" || fail "--strict exigio historia a un FTD con Claridad completa: $(grep Strict "$TMP/g.log" | head -3)"

cp -R "$EX" "$TMP/ftd-missing"
perl -pi -e 's/^\*\*Historia:\*\*.*/**Historia:** `work\/stories\/no-existe.md`/' "$TMP/ftd-missing/ftd.md"
gov "$TMP/ftd-missing" > "$TMP/g.log"; grep -q 'no existe la historia citada' "$TMP/g.log" || fail "--strict no detecto una historia citada inexistente"

# FTD: la seccion ## Claridad es obligatoria, llena y sin preguntas abiertas.
cp -R "$TMP/ftd-no-ref" "$TMP/ftd-open-q"
perl -pi -e 's/^\| 1 \| (.*) \| Respondida \|$/| 1 | $1 | Abierta |/' "$TMP/ftd-open-q/ftd.md"
gov "$TMP/ftd-open-q" > "$TMP/g.log" && fail "--strict acepto un FTD con una pregunta de Claridad abierta"
grep -q 'sin responder' "$TMP/g.log" || fail "--strict no listo la pregunta de Claridad abierta"

cp -R "$TMP/ftd-no-ref" "$TMP/ftd-no-clarity"
perl -0pi -e 's/## Claridad.*?(?=## Intencion)//s' "$TMP/ftd-no-clarity/ftd.md"
gov "$TMP/ftd-no-clarity" > "$TMP/g.log" && fail "--strict acepto un FTD sin seccion Claridad"
grep -q 'sin seccion ## Claridad' "$TMP/g.log" || fail "--strict no reporto la falta de ## Claridad"

cp -R "$TMP/ftd-no-ref" "$TMP/ftd-no-done"
perl -pi -e 's/^- \*\*Hecho cuando:\*\*.*\n//' "$TMP/ftd-no-done/ftd.md"
gov "$TMP/ftd-no-done" > "$TMP/g.log"; grep -q "sin 'Hecho cuando'" "$TMP/g.log" || fail "--strict no exigio 'Hecho cuando'"

SCF="$PKG/work/features/2026-10-14-quick"
bash "$PKG/install/scaffold-feature.sh" --ftd quick 2026-10-14 >/dev/null
gov "$SCF" > "$TMP/g.log"; grep -q 'Claridad del ftd.md tiene placeholders' "$TMP/g.log" || fail "--strict no detecto la Claridad sin llenar de un FTD nuevo"
grep -q 'no cita su historia' "$TMP/g.log" && fail "--strict exigio historia a un FTD nuevo (debe ser opcional)"

# Feature CP0-CP5: la historia se cita en cp0-intake.
CP="$PKG/work/features/2026-10-14-cp-story"
bash "$PKG/install/scaffold-feature.sh" cp-story 2026-10-14 >/dev/null
gov "$CP" > "$TMP/g.log"; grep -q 'cp0-intake.md no cita su historia' "$TMP/g.log" || fail "--strict no exigio historia en cp0-intake"
printf '\nExcepcion Ready: hotfix productivo aprobado por el PO en el canal de incidentes.\n' >> "$CP/cp0-intake.md"
gov "$CP" > "$TMP/g.log"; grep -q 'no cita su historia' "$TMP/g.log" && fail "--strict ignoro la Excepcion Ready declarada en la feature"
grep -q 'Excepcion Ready declarada' "$TMP/g.log" || fail "--strict no aviso de la Excepcion Ready"

if [ -n "$PWSH_BIN" ]; then
  VGP="$PKG/install/verify-governance.ps1"
  "$PWSH_BIN" -NoProfile -File "$VGP" -RootDir "$PKG" -FeatureDir "$EX" -Strict >/dev/null 2>&1 ||
    fail "verify-governance.ps1 -Strict rechazo el FTD de ejemplo con historia LISTA"
  out="$("$PWSH_BIN" -NoProfile -File "$VGP" -RootDir "$PKG" -FeatureDir "$TMP/ftd-not-ready" -Strict 2>&1)" &&
    fail "verify-governance.ps1 -Strict acepto un FTD cuya historia no esta LISTA"
  printf '%s' "$out" | grep -q 'Decision del PO' || fail "verify-governance.ps1 no listo el pendiente de la historia"
  "$PWSH_BIN" -NoProfile -File "$VGP" -RootDir "$PKG" -FeatureDir "$TMP/ftd-no-ref" -Strict > "$TMP/g.log" 2>&1 ||
    fail "verify-governance.ps1 exigio historia a un FTD con Claridad completa"
  "$PWSH_BIN" -NoProfile -File "$VGP" -RootDir "$PKG" -FeatureDir "$TMP/ftd-open-q" -Strict > "$TMP/g.log" 2>&1 &&
    fail "verify-governance.ps1 acepto un FTD con una pregunta de Claridad abierta"
  grep -q 'sin responder' "$TMP/g.log" || fail "verify-governance.ps1 no listo la pregunta de Claridad abierta"
  "$PWSH_BIN" -NoProfile -File "$VGP" -RootDir "$PKG" -FeatureDir "$TMP/ftd-no-clarity" -Strict > "$TMP/g.log" 2>&1
  grep -q 'sin seccion ## Claridad' "$TMP/g.log" || fail "verify-governance.ps1 no reporto la falta de ## Claridad"
  "$PWSH_BIN" -NoProfile -File "$VGP" -RootDir "$PKG" -FeatureDir "$SCF" -Strict > "$TMP/g.log" 2>&1
  grep -q 'Claridad del ftd.md tiene placeholders' "$TMP/g.log" || fail "verify-governance.ps1 no detecto la Claridad sin llenar"
fi

# --- 5. scaffold --story ---
bash "$PKG/install/scaffold-feature.sh" --story pago-qr 2026-10-14 >/dev/null || fail "scaffold-feature --story fallo"
S1="$PKG/work/stories/2026-10-14-pago-qr.md"
[ -f "$S1" ] || fail "scaffold --story no creo el expediente"
grep -q '^\*\*Readiness:\*\* BORRADOR' "$S1" || fail "el expediente nuevo no inicia en BORRADOR"
grep -q '^\*\*Fecha de aprobacion:\*\* `<yyyy-mm-dd>`' "$S1" || fail "scaffold --story lleno la fecha de aprobacion del PO"
bash "$VS" "$S1" >/dev/null 2>&1 && fail "un expediente recien creado paso el gate"
bash "$PKG/install/scaffold-feature.sh" --story pago-qr 2026-10-14 >/dev/null 2>&1 && fail "scaffold --story sobrescribio un expediente existente"
if [ -n "$PWSH_BIN" ]; then
  (cd "$PKG" && "$PWSH_BIN" -NoProfile -File install/scaffold-feature.ps1 -Slug pago-qr-ps -Date 2026-10-14 -Story >/dev/null) ||
    fail "scaffold-feature.ps1 -Story fallo"
  [ "$(sed 's/pago-qr-ps/pago-qr/' "$PKG/work/stories/2026-10-14-pago-qr-ps.md" | tr -d '\r')" = "$(tr -d '\r' < "$S1")" ] ||
    fail "scaffold --story y -Story generan expedientes distintos"
fi

if [ "$failures" -ne 0 ]; then
  echo "RESULTADO: $failures fallo(s) en el gate de historia lista." >&2
  exit 1
fi
echo "OK: gate de historia lista (verify-story, --strict, scaffold --story)."
