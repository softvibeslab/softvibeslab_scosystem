#!/usr/bin/env bash
# Hook PostToolUse (Edit|Write) de Claude Code para el Softlab (macOS/Linux).
# Equivalente de posttooluse-remind.ps1: si se edito una fuente neutral, recuerda regenerar.

command -v perl > /dev/null 2>&1 || exit 0

exec perl -MJSON::PP -e '
local $/;
my $payload = eval { JSON::PP->new->decode(scalar <STDIN>) };
exit 0 unless ref $payload eq "HASH" && ref $payload->{tool_input} eq "HASH";
my $fp = defined $payload->{tool_input}{file_path} ? "$payload->{tool_input}{file_path}" : "";
if ($fp =~ m{(agents-neutral|skills-neutral|rules-neutral)[\\/].+\.md$}) {
  print "Fuente neutral modificada: regenera los adapters con install/build-adapters.sh (o .ps1) y commitea fuente + generado juntos (build-adapters --check falla si divergen).\n";
}
exit 0;
'
