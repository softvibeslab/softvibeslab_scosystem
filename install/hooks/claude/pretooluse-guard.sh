#!/usr/bin/env bash
# Hook PreToolUse (Edit|Write) de Claude Code para el Softlab (macOS/Linux).
# Equivalente exacto de pretooluse-guard.ps1; lo invoca run-hook.sh cuando no hay PowerShell.
# 1. Bloquea ediciones directas a artefactos GENERADOS (se editan las fuentes neutrales).
# 2. Bloquea escritura de posibles secretos/credenciales (privacy by default).
# Salida: exit 2 = bloquear (stderr explica a Claude por que); exit 0 = permitir.

command -v perl > /dev/null 2>&1 || exit 0

exec perl -MJSON::PP -e '
local $/;
my $raw = <STDIN>;
my $payload = eval { JSON::PP->new->decode($raw) };
exit 0 unless ref $payload eq "HASH";   # sin payload legible, no bloquear
my $ti = $payload->{tool_input};
exit 0 unless ref $ti eq "HASH";

# --- 1. Proteccion de artefactos generados ---
my $fp = defined $ti->{file_path} ? "$ti->{file_path}" : "";
if ($fp ne "") {
  (my $rel = $fp) =~ s{\\}{/}g;
  (my $cwd = defined $payload->{cwd} ? "$payload->{cwd}" : "") =~ s{\\}{/}g;
  if ($cwd ne "" && index(lc $rel, lc $cwd) == 0) {
    $rel = substr($rel, length $cwd);
    $rel =~ s{^/+}{};
  }
  for my $g (".claude/agents/", ".claude/skills/", ".claude/rules/", "adapters/out/") {
    if (index(lc $rel, lc $g) == 0) {
      print STDERR "BLOQUEADO: \x27$rel\x27 es un artefacto GENERADO. Edita la fuente neutral (agents-neutral/, skills-neutral/, rules-neutral/) y corre install/build-adapters.sh (o .ps1) para regenerar.\n";
      exit 2;
    }
  }
}

# --- 2. Escaneo de secretos en el contenido a escribir ---
my @texts = grep { defined && $_ ne "" } map { $ti->{$_} } qw(content new_string);
my @patterns = (
  qr/(?i)(password|passwd|pwd)\s*[=:]\s*["\x27][^"\x27\s]{6,}["\x27]/,
  qr/(?i)(api[_-]?key|client[_-]?secret|access[_-]?token|auth[_-]?token)\s*[=:]\s*["\x27][A-Za-z0-9+\/_\-.]{16,}["\x27]/,
  qr/-----BEGIN [A-Z ]*PRIVATE KEY-----/,
  qr/AKIA[0-9A-Z]{16}/,
  qr/(?i)(Server|Data Source)=[^;\r\n]+;[^\r\n]*(Password|Pwd)\s*=\s*[^;<\{\$\r\n]{4,}/,
  qr/eyJ[A-Za-z0-9_-]{20,}\.eyJ[A-Za-z0-9_-]{20,}/,
);
# Marcadores de placeholder: si el match los contiene, es ejemplo/plantilla, no un secreto real.
my $placeholder = qr/(?i)(<|\{\{|\$\{|\$env:|%[A-Z_]+%|xxx|changeme|example|placeholder|your[-_]|dummy|fake|redacted|secreto|contrasena|1234|\bTODO\b)/;

for my $t (@texts) {
  for my $p (@patterns) {
    while ($t =~ /$p/g) {
      my $m = $&;
      next if $m =~ $placeholder;
      print STDERR "BLOQUEADO: posible secreto o credencial real en el contenido (privacy by default del Softlab). Usa placeholders (<VALOR>, \${VAR}) o variables de entorno; los secretos reales nunca se escriben en el repo.\n";
      exit 2;
    }
  }
}
exit 0;
'
