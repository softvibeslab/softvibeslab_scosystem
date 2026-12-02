#!/usr/bin/env bash
set -euo pipefail

# Genera un dashboard estatico con el estado CP0-CP5 de cada feature en work/features/.
#
# Uso:
#   ./install/build-features-dashboard.sh [ROOT_DIR] [--out <archivo.html>]

PACKAGE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ "$(basename "$PACKAGE_DIR")" = ".softlab" ]; then
  DEFAULT_ROOT="$(dirname "$PACKAGE_DIR")"
else
  DEFAULT_ROOT="$PACKAGE_DIR"
fi
ROOT_DIR="${1:-$DEFAULT_ROOT}"
OUT="$ROOT_DIR/work/features-status.html"
[ "${2:-}" = "--out" ] && OUT="${3:-$OUT}"

FEAT_DIR="$ROOT_DIR/work/features"
mkdir -p "$(dirname "$OUT")"

rows=""
count=0
if [ -d "$FEAT_DIR" ]; then
  for d in "$FEAT_DIR"/*/; do
    [ -d "$d" ] || continue
    count=$((count + 1))
    name="$(basename "$d")"
    if [ -f "$d/ftd.md" ] && ! ls "$d" | grep -qi 'cp0-intake'; then
      # Carril FTD: un solo documento; se muestra su estado en lugar de CP0-CP5.
      st="$(sed -n 's/^\*\*Status:\*\* *//p' "$d/ftd.md" | head -1)"
      rows="$rows<tr><td class=\"name\">$name</td><td colspan=\"6\">FTD &middot; ${st:-sin estado}</td><td><b>FTD</b></td></tr>"
      continue
    fi
    cells=""; done_n=0
    for cp in cp0-intake cp1-srs cp2-spec cp3-implementation-plan cp4-validation cp5-closure; do
      if ls "$d" 2>/dev/null | grep -qi "$cp"; then
        cells="$cells<td class=\"ok\">OK</td>"; done_n=$((done_n + 1))
      else
        cells="$cells<td class=\"no\">-</td>"
      fi
    done
    pct=$(( done_n * 100 / 6 ))
    rows="$rows<tr><td class=\"name\">$name</td>$cells<td><b>$pct%</b></td></tr>"
  done
fi
[ "$count" -eq 0 ] && rows="<tr><td colspan=\"8\">Sin features en work/features/. Crea una con install/scaffold-feature.sh.</td></tr>"

cat > "$OUT" <<HTML
<!doctype html>
<html lang="es"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Estado de Features | Softlab</title>
<style>
 body{font-family:Inter,system-ui,Arial,sans-serif;margin:0;background:#f3f8fc;color:#071b4d;padding:28px}
 h1{font-size:28px;margin:0 0 4px} p.sub{color:#52657e;margin:0 0 20px}
 table{border-collapse:collapse;width:100%;background:#fff;border:1px solid #d9e4f1;border-radius:8px;overflow:hidden}
 th,td{padding:10px 12px;text-align:center;border-bottom:1px solid #eef3f9;font-size:14px}
 th{background:#062f62;color:#fff;font-weight:700} td.name{text-align:left;font-weight:700}
 td.ok{color:#1c7a36;font-weight:800} td.no{color:#b0bcca}
 .foot{margin-top:14px;color:#52657e;font-size:13px}
</style></head><body>
<h1>Estado de Features</h1>
<p class="sub">Progreso CP0-CP5 por iniciativa en work/features/ (generado estaticamente).</p>
<table>
<thead><tr><th>Feature</th><th>CP0</th><th>CP1</th><th>CP2</th><th>CP3</th><th>CP4</th><th>CP5</th><th>Avance</th></tr></thead>
<tbody>$rows</tbody>
</table>
<p class="foot">Regenera con install/build-features-dashboard.sh tras avanzar una feature. Gate de merge: CP2 (spec) presente.</p>
</body></html>
HTML

echo "OK: dashboard generado en $OUT ($count feature(s))."
