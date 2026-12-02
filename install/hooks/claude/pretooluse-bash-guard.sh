#!/usr/bin/env bash
# Hook PreToolUse (Bash|PowerShell) de Claude Code para el Softlab (macOS/Linux).
# Equivalente exacto de pretooluse-bash-guard.ps1; lo invoca run-hook.sh cuando no hay PowerShell.
# Ante un comando que destruye trabajo o historia compartida sin deshacer, pide confirmacion
# a la persona (permissionDecision "ask"); nunca bloquea. Solo juzga lo que se EJECUTA: una
# mencion citada (echo "git reset --hard") no cuenta; bash -c "..." y eval '...' si.
# Falla abierto: payload ilegible o error interno = permitir. Apagado: SOFTLAB_BASH_GUARD=off.
# Salida: exit 0 siempre; stdout JSON solo cuando hay que preguntar.

[ "${SOFTLAB_BASH_GUARD:-}" = "off" ] && exit 0
command -v perl > /dev/null 2>&1 || exit 0

perl -MJSON::PP -e '
local $/;
my $raw = <STDIN>;
my $payload = eval { JSON::PP->new->decode($raw) };
exit 0 unless ref $payload eq "HASH";   # sin payload legible, no preguntar
my $ti = $payload->{tool_input};
exit 0 unless ref $ti eq "HASH" && defined $ti->{command} && !ref $ti->{command};
my $cmd = "$ti->{command}";
exit 0 if $cmd eq "";

my @segs;      # [bin, args (texto restaurado), args (citas en blanco)]
my $runs_db = 0;
my $DB = qr/^(sqlite3|sqlcmd|psql|mysql|mariadb|mongosh|mongo|duckdb|invoke-sqlcmd)$/;
my $WRAP = qr/^(sudo|doas|env|command|time|nohup|exec|xargs)$/;
my $SHELL = qr/^(bash|sh|zsh|dash|ksh|pwsh|powershell)$/;

# Parte el comando en segmentos ejecutados. El texto citado se reemplaza por \x01n\x01 para
# que sus ; | && no partan nada ni sus palabras parezcan comandos; se restaura al juzgar.
sub parse {
  my ($s, $depth) = @_;
  return if $depth > 3;
  my @q;
  $s =~ s/(["\x27])(.*?)\1/push @q, $2; "\x01" . $#q . "\x01"/gse;
  my $restore = sub { my $t = shift; $t =~ s/\x01(\d+)\x01/$q[$1]/g; $t };
  for my $seg (split /&&|\|\||[;|&\n]/, $s) {
    my @tok = grep { length } split /\s+/, $seg;
    shift @tok while @tok && ($tok[0] =~ /^[A-Za-z_][A-Za-z0-9_]*=/ || lc($tok[0]) =~ $WRAP);
    next unless @tok;
    my $bin = lc $restore->($tok[0]);
    $bin =~ s{.*[/\\]}{};
    $bin =~ s/\.exe$//;
    if ($bin =~ $SHELL) {
      shift @tok;
      shift @tok while @tok && $tok[0] =~ /^-/;
      parse($restore->($tok[0]), $depth + 1) if @tok && $tok[0] =~ /^\x01\d+\x01$/;
      next;
    }
    if ($bin eq "eval" || $bin eq "invoke-expression") {
      parse($restore->(join " ", @tok[1 .. $#tok]), $depth + 1);
      next;
    }
    $runs_db = 1 if $bin =~ $DB;
    my @blank = @tok[1 .. $#tok];
    push @segs, [$bin, [map { $restore->($_) } @blank], \@blank];
  }
}
eval { parse($cmd, 0) };
exit 0 if $@;

my $ROOTISH = qr{^(/|/\*|~/?|\$HOME/?|\$\{HOME\}/?|\.|\./|\.\.|\.\./|\*|\.git/?|[A-Za-z]:\\?|\\|\$env:USERPROFILE\\?|\$env:HOMEDRIVE\\?)$}i;

sub git_why {
  my @a = @{ $_[0] };
  while (@a) {   # opciones globales: git -C dir, -c k=v, --git-dir=...
    if ($a[0] eq "-C" || $a[0] eq "-c") { splice @a, 0, 2; next }
    if ($a[0] =~ /^--/) { shift @a; next }
    last;
  }
  my $sub = shift(@a) // "";
  my %has = map { $_ => 1 } @a;
  if ($sub eq "push" && grep { /^(--force|-f|--force-with-lease(=.*)?)$/ || /^\+./ } @a) {
    return "fuerza el push y puede reescribir historia compartida (git push --force, --force-with-lease o +refspec)";
  }
  return "descarta cambios sin commit y puede botar commits (git reset --hard)" if $sub eq "reset" && $has{"--hard"};
  return "borra para siempre archivos no versionados (git clean -f)"
    if $sub eq "clean" && grep { /^--force$/ || /^-[A-Za-z]*f/ } @a;
  return "descarta todos los cambios sin commit del arbol (git checkout . / git restore .)"
    if ($sub eq "checkout" && $has{"."})
    || ($sub eq "restore" && $has{"."} && !(($has{"--staged"} || $has{"-S"}) && !($has{"--worktree"} || $has{"-W"})));
  return "se salta los hooks del proyecto (--no-verify)"
    if $sub =~ /^(commit|push|merge|rebase|am|cherry-pick)$/ && ($has{"--no-verify"} || ($sub eq "commit" && $has{"-n"}));
  return "borra una rama aunque su trabajo no este mergeado (git branch -D)"
    if $sub eq "branch" && ($has{"-D"} || ($has{"--delete"} && $has{"--force"}));
  return;
}

sub why {
  my $blank_all = $cmd;
  $blank_all =~ s/(["\x27]).*?\1/""/gs;
  return "ejecuta un script descargado sin revisarlo (curl|bash, iwr|iex)"
    if $blank_all =~ /\b(curl|wget|iwr|irm|invoke-webrequest|invoke-restmethod)\b[^;&\n]*\|\s*(sudo\s+)?(sh|bash|zsh|iex|invoke-expression)\b/i;
  for my $s (@segs) {
    my ($bin, $args, $blank) = @$s;
    if ($bin eq "git") { my $w = git_why($blank); return $w if $w; }
    if ($bin eq "rm") {
      my @f = grep { /^-/ } @$blank;
      my $r = grep { /^--recursive$/ || /^-[A-Za-z]*[rR]/ } @f;
      my $fo = grep { /^--force$/ || /^-[A-Za-z]*f/ } @f;
      return "borra recursivamente el proyecto, el home o la raiz (rm -rf)"
        if $r && $fo && grep { !/^-/ && $_ =~ $ROOTISH } @$args;
    }
    if ($bin =~ /^(remove-item|ri|rd|rmdir|del|erase)$/) {
      my $r = grep { /^-r/i } @$blank;
      my $fo = grep { /^-fo/i } @$blank;
      return "borra recursivamente el proyecto, el home o la raiz (Remove-Item -Recurse -Force)"
        if $r && $fo && grep { !/^-/ && $_ =~ $ROOTISH } @$args;
    }
    return "escribe directo sobre un disco y puede destruirlo (dd of=/dev/...)" if $bin eq "dd" && grep { m{^of=/dev/} } @$args;
    return "formatea un sistema de archivos (mkfs)" if $bin =~ /^mkfs(\.\w+)?$/;
  }
  if ($runs_db) {
    return "borra una base, esquema o tabla completa (DROP)" if $cmd =~ /\bdrop\s+(database|schema|table)\b/i;
    return "vacia una tabla completa (TRUNCATE)" if $cmd =~ /\btruncate\s+(table\s+)?\w/i;
    for my $st (split /;/, $cmd) {
      return "borra TODAS las filas (DELETE sin WHERE)" if $st =~ /\bdelete\s+from\s+\S/i && $st !~ /\bwhere\b/i;
      return "reescribe TODAS las filas (UPDATE sin WHERE)" if $st =~ /\bupdate\s+\S+\s+set\b/i && $st !~ /\bwhere\b/i;
    }
    return "borra una coleccion o todos sus documentos" if $cmd =~ /\.drop\(\s*\)|dropdatabase\s*\(|deletemany\(\s*\{\s*\}\s*\)/i;
  }
  return;
}

my $w = eval { why() };
exit 0 unless $w;
print JSON::PP->new->encode({ hookSpecificOutput => {
  hookEventName => "PreToolUse",
  permissionDecision => "ask",
  permissionDecisionReason => "Softlab: este comando $w. No se puede deshacer, asi que la persona lo confirma. Si hay una alternativa acotada (rutas exactas, WHERE, respaldo previo), proponla antes.",
} });
exit 0;
' 2>/dev/null
exit 0
