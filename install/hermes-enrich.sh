#!/usr/bin/env bash
set -uo pipefail

# Cliente de Hermes (base de conocimiento externa opcional) para enriquecer historias.
# Equivalente Windows: install/hermes-enrich.ps1. Guia: docs/hermes-integration.md
#
# Uso:
#   hermes-enrich.sh --title <texto> --description <texto> --out <respuesta.json>
#                    [--repo <nombre-exacto>]... [--branch <rama>] [--stage <CP0|CP1|...>]
#                    [--client <cliente>] [--project <proyecto>] [--business-context <texto>]
#                    [--outputs a,b,c] [--request-id <id>] [--dry-run]
#   hermes-enrich.sh --check            # configuracion + /health (no consume enriquecimiento)
#
# Configuracion (nunca en el repo): variables HERMES_URL y HERMES_BRIDGE_TOKEN (o
# HERMES_TOKEN); si faltan, se leen de ${HERMES_ENV_FILE:-~/.softlab/hermes.env}
# (lineas CLAVE=valor, permisos 600; lo crea install/setup-hermes.*).
# El token nunca se imprime ni se pasa como argumento de otro proceso.
#
# Salida: 0 ok | 2 uso | 3 configuracion | 4 autenticacion (401/403) | 5 red o timeout
#         6 otro error HTTP | 7 respuesta invalida

DEFAULT_OUTPUTS="questions,acceptance_criteria,business_rules,risks,test_scenarios,test_data,design_status,estimate,technical_impact,traceability"
TITLE="" DESCRIPTION="" OUT="" BRANCH="" STAGE="" CLIENT="" PROJECT="" CONTEXT="" OUTPUTS="$DEFAULT_OUTPUTS"
REQUEST_ID="" DRY_RUN=0 CHECK=0
REPOS=()

usage() { sed -n '4,22p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
while [ $# -gt 0 ]; do
  case "$1" in
    --title) TITLE="${2:-}"; shift 2 ;;
    --description) DESCRIPTION="${2:-}"; shift 2 ;;
    --out) OUT="${2:-}"; shift 2 ;;
    --repo) REPOS+=("${2:-}"); shift 2 ;;
    --branch) BRANCH="${2:-}"; shift 2 ;;
    --stage) STAGE="${2:-}"; shift 2 ;;
    --client) CLIENT="${2:-}"; shift 2 ;;
    --project) PROJECT="${2:-}"; shift 2 ;;
    --business-context) CONTEXT="${2:-}"; shift 2 ;;
    --outputs) OUTPUTS="${2:-}"; shift 2 ;;
    --request-id) REQUEST_ID="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --check) CHECK=1; shift ;;
    -h|--help) usage ;;
    *) echo "hermes-enrich: argumento desconocido: $1" >&2; usage ;;
  esac
done

command -v perl > /dev/null 2>&1 || { echo "hermes-enrich: se requiere perl (incluido en macOS y Git for Windows)." >&2; exit 3; }

# --- Configuracion: entorno primero, luego el archivo local (sin ejecutarlo) ---
ENV_FILE="${HERMES_ENV_FILE:-$HOME/.softlab/hermes.env}"
read_env() { # read_env <CLAVE>
  [ -f "$ENV_FILE" ] || return 0
  sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$ENV_FILE" | tail -n 1 | tr -d '\r' | sed 's/[[:space:]]*$//; s/^"\(.*\)"$/\1/'
}
URL="${HERMES_URL:-$(read_env HERMES_URL)}"
TOKEN="${HERMES_BRIDGE_TOKEN:-${HERMES_TOKEN:-}}"
[ -n "$TOKEN" ] || TOKEN="$(read_env HERMES_BRIDGE_TOKEN)"
[ -n "$TOKEN" ] || TOKEN="$(read_env HERMES_TOKEN)"
URL="${URL%/}"

config_error() {
  echo "hermes-enrich: $1" >&2
  echo "Configura Hermes con install/setup-hermes.sh (o .ps1) o define HERMES_URL y HERMES_BRIDGE_TOKEN." >&2
  exit 3
}

if [ "$CHECK" -eq 1 ]; then
  [ -n "$URL" ] || config_error "falta HERMES_URL."
  [ -n "$TOKEN" ] || config_error "falta el token (HERMES_BRIDGE_TOKEN)."
  if [ -f "$ENV_FILE" ] && [ "$(uname -s | cut -c1-5)" != "MINGW" ]; then
    perms="$(ls -l "$ENV_FILE" | cut -c1-10)"
    [ "$perms" = "-rw-------" ] || echo "AVISO: $ENV_FILE tiene permisos $perms; usa chmod 600." >&2
  fi
  health="$(curl -sS --max-time 20 "$URL/health" 2>&1)" || { echo "hermes-enrich: Hermes no responde en $URL/health: $health" >&2; exit 5; }
  printf '%s' "$health" | grep -q '"ok"' || { echo "hermes-enrich: /health respondio: $health" >&2; exit 6; }
  echo "OK: Hermes responde en $URL (health ok); token configurado (no se muestra)."
  exit 0
fi

[ -n "$TITLE" ] && [ -n "$DESCRIPTION" ] || { echo "hermes-enrich: --title y --description son obligatorios." >&2; usage; }
[ "$DRY_RUN" -eq 1 ] || [ -n "$OUT" ] || { echo "hermes-enrich: --out es obligatorio." >&2; usage; }
[ -n "$REQUEST_ID" ] || REQUEST_ID="harness-$(date +%Y%m%d%H%M%S)-$$"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/hermes-enrich.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

# --- Request: JSON armado por perl desde variables de entorno (escape correcto) ---
REPO_LIST=""
for r in ${REPOS[@]+"${REPOS[@]}"}; do REPO_LIST="${REPO_LIST}${r}"$'\n'; done
HE_TITLE="$TITLE" HE_DESCRIPTION="$DESCRIPTION" HE_REPOS="$REPO_LIST" HE_BRANCH="$BRANCH" \
HE_STAGE="$STAGE" HE_CLIENT="$CLIENT" HE_PROJECT="$PROJECT" HE_CONTEXT="$CONTEXT" \
HE_OUTPUTS="$OUTPUTS" HE_REQUEST_ID="$REQUEST_ID" perl -MJSON::PP -e '
  my %e = %ENV;
  my @repos = grep { length } split /\n/, ($e{HE_REPOS} // "");
  my %req = (
    operation => "enrich_user_story",
    request_id => $e{HE_REQUEST_ID},
    story => { title => $e{HE_TITLE}, description => $e{HE_DESCRIPTION} },
    requested_outputs => [ grep { length } map { s/^\s+|\s+$//gr } split /,/, $e{HE_OUTPUTS} ],
    mode => "draft_only",
    constraints => [
      "Consulta memoria y herramientas de conocimiento disponibles; inspecciona codigo pertinente cuando sea necesario.",
      "Cita las fuentes efectivamente consultadas y el commit analizado cuando este disponible.",
      "Distingue fuentes consultadas de propuestas o informacion pendiente.",
      "No inventes capacidades, reglas de negocio ni evidencias.",
      "Si una fuente no esta disponible, indicalo.",
      "Solo consulta y genera la respuesta; no modifiques archivos ni escribas en sistemas externos.",
    ],
  );
  $req{repo_candidates} = \@repos if @repos;
  for my $k (qw(branch stage client project)) { my $v = $e{"HE_" . uc $k}; $req{$k} = $v if length($v // ""); }
  $req{business_context} = length($e{HE_CONTEXT} // "") ? $e{HE_CONTEXT}
    : (@repos ? "Enriquece la historia con conocimiento autorizado de Hermes y evidencia de los repositorios indicados."
              : "Enriquece la historia con conocimiento autorizado de Hermes.");
  print JSON::PP->new->utf8(0)->canonical->pretty->encode(\%req);
' > "$TMP/request.json" || { echo "hermes-enrich: no se pudo construir el request." >&2; exit 2; }

if [ "$DRY_RUN" -eq 1 ]; then
  cat "$TMP/request.json"
  exit 0
fi

[ -n "$URL" ] || config_error "falta HERMES_URL."
[ -n "$TOKEN" ] || config_error "falta el token (HERMES_BRIDGE_TOKEN)."

echo "Hermes: enriqueciendo '$TITLE' (request_id $REQUEST_ID; puede tardar varios minutos)..." >&2
# El header de autorizacion viaja por stdin (-H @-): el token no aparece en la lista de procesos.
code="$(printf 'Authorization: Bearer %s\n' "$TOKEN" |
  curl -sS --max-time "${HERMES_TIMEOUT:-420}" -X POST "$URL/v1/enrich-user-story" \
    -H @- -H 'Content-Type: application/json' --data-binary @"$TMP/request.json" \
    -o "$TMP/response.json" -w '%{http_code}' 2> "$TMP/curl.err")"
rc=$?
if [ "$rc" -ne 0 ]; then
  echo "hermes-enrich: error de red o timeout (curl $rc): $(head -c 300 "$TMP/curl.err")" >&2
  exit 5
fi
case "$code" in
  200) ;;
  401|403) echo "hermes-enrich: Hermes rechazo el token (HTTP $code). Revisa o rota el token con install/setup-hermes.*" >&2; exit 4 ;;
  *) echo "hermes-enrich: Hermes respondio HTTP $code: $(head -c 300 "$TMP/response.json")" >&2; exit 6 ;;
esac

perl -MJSON::PP -e 'local $/; open my $h, "<", shift or die; JSON::PP->new->decode(<$h>)' "$TMP/response.json" 2>/dev/null ||
  { echo "hermes-enrich: la respuesta no es JSON valido." >&2; exit 7; }
mkdir -p "$(dirname "$OUT")"
cp "$TMP/response.json" "$OUT"

# Respaldo de Hermes: a veces entrega el JSON real dentro de markdown_summary, precedido por
# lineas de log ("Hermes textual fallback"). Se extrae a <out>.extracted.json (la respuesta
# original se conserva para auditoria) y el resumen usa el contenido extraido.
SUMMARY_FILE="$OUT"
EXTRACTED="${OUT%.json}.extracted.json"
if perl -MJSON::PP -e '
  local $/; open my $h, "<", shift or die; my $d = JSON::PP->new->decode(<$h>);
  my $m = ref $d eq "HASH" ? ($d->{markdown_summary} // "") : "";
  my $i = index($m, "{"); exit 1 if $i < 0;
  my ($inner) = eval { JSON::PP->new->decode_prefix(substr($m, $i)) };
  exit 1 unless ref $inner eq "HASH" && grep { exists $inner->{$_} } qw(acceptance_criteria questions questions_by_role test_scenarios);
  open my $o, ">", shift or die; print $o JSON::PP->new->utf8(0)->canonical->pretty->encode($inner);
' "$OUT" "$EXTRACTED" 2>/dev/null; then
  echo "Hermes entrego el JSON dentro de markdown_summary; extraido en $EXTRACTED" >&2
  SUMMARY_FILE="$EXTRACTED"
fi

# Resumen generico: el esquema de respuesta de Hermes varia segun la peticion (listas de
# objetos o de textos con estado VERIFICADO/PENDIENTE/PROPUESTO). Se guarda integra y aqui
# solo se resume; el mapeo al expediente lo hace /enrich.
perl -MJSON::PP -e '
  local $/; open my $h, "<", shift or die; my $d = JSON::PP->new->decode(<$h>);
  my $out = shift;
  my $short = sub { my $t = shift // ""; $t = JSON::PP->new->canonical->encode($t) if ref $t; $t =~ s/\s+/ /g; length($t) > 140 ? substr($t, 0, 137) . "..." : $t };
  print "OK: respuesta de Hermes guardada en $out\n";
  printf "  estado: %s | confianza: %s\n", ($d->{status} // "-"), ($d->{confidence} // "-");
  print "  resumen: ", $short->($d->{summary}), "\n" if defined $d->{summary};
  for my $k (sort keys %$d) {
    next if $k =~ /^(evidence|sources_used|limitations)$/;
    my $v = $d->{$k};
    printf "  %-22s %d elemento(s)\n", $k, scalar @$v if ref $v eq "ARRAY";
    printf "  %-22s objeto (%d campos)\n", $k, scalar keys %$v if ref $v eq "HASH";
  }
  my $ev = $d->{evidence};
  my @src = ref $ev eq "ARRAY" ? @$ev : ref $ev eq "HASH" ? @{ $ev->{sources} // [] } : ();
  push @src, @{ $d->{sources_used} } if ref $d->{sources_used} eq "ARRAY";
  printf "  fuentes declaradas por Hermes: %d\n", scalar @src;
  my $n = 0;
  for my $s (@src) {
    last if ++$n > 8;
    my $txt = ref $s eq "HASH" ? ($s->{source} // "?") . " [" . ($s->{status} // $s->{type} // "sin estado") . "]" : $s;
    print "    - ", $short->($txt), "\n";
  }
  print "    ... (", scalar(@src) - 8, " mas en el archivo)\n" if @src > 8;
  my @lim = ref $d->{limitations} eq "ARRAY" ? @{ $d->{limitations} } : ref $ev eq "HASH" && ref $ev->{limitations} eq "ARRAY" ? @{ $ev->{limitations} } : ();
  print "  limitaciones declaradas: ", scalar @lim, "\n";
  print "  Nota: HTTP 200 no prueba que se consultaron fuentes; usa solo las que Hermes declara consultadas.\n";
' "$SUMMARY_FILE" "$SUMMARY_FILE"
