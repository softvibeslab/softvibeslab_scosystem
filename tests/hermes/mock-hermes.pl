#!/usr/bin/env perl
# Hermes simulado para pruebas sin red (solo modulos estandar de perl).
# Uso: perl mock-hermes.pl <archivo-puerto> <dir-fixtures> <token-valido> <archivo-ultimo-request>
#   GET  /health                 -> {"status":"ok"}
#   POST /v1/enrich-user-story   -> 401 si el Bearer no coincide; si request_id contiene
#        "slow" duerme 5 s (timeout), "badjson" responde texto no JSON, "list" usa la
#        respuesta con evidence en forma de lista; en otro caso response-dict.json.
use strict;
use warnings;
use IO::Socket::INET;

my ($port_file, $fixtures, $token, $last_req) = @ARGV;
my $server = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => 0, Listen => 5, ReuseAddr => 1, Proto => 'tcp')
  or die "no se pudo abrir el socket: $!";
open my $pf, '>', $port_file or die $!; print $pf $server->sockport; close $pf;

sub slurp { my $f = shift; open my $h, '<:raw', $f or die "$f: $!"; local $/; my $c = <$h>; close $h; return $c; }
sub reply {
  my ($c, $code, $body) = @_;
  my %msg = (200 => 'OK', 401 => 'Unauthorized', 404 => 'Not Found');
  print $c "HTTP/1.1 $code " . ($msg{$code} // 'X') . "\r\nContent-Type: application/json; charset=utf-8\r\n"
         . "Content-Length: " . length($body) . "\r\nConnection: close\r\n\r\n" . $body;
}

while (my $c = $server->accept) {
  binmode $c;
  my $request_line = <$c> // next;
  my %h;
  while (my $line = <$c>) {
    $line =~ s/\r?\n$//;
    last if $line eq '';
    my ($k, $v) = split /:\s*/, $line, 2;
    $h{lc $k} = $v if defined $v;
  }
  my $body = '';
  read($c, $body, $h{'content-length'}) if $h{'content-length'};
  my ($method, $path) = split / /, $request_line;
  if ($method eq 'GET' && $path eq '/health') { reply($c, 200, '{"status": "ok"}'); }
  elsif ($method eq 'POST' && $path eq '/v1/enrich-user-story') {
    if (open my $lr, '>:raw', $last_req) { print $lr $body; close $lr; }
    if (($h{authorization} // '') ne "Bearer $token") { reply($c, 401, '{"status": "unauthorized"}'); }
    elsif ($body =~ /"request_id"\s*:\s*"[^"]*slow/) { sleep 5; reply($c, 200, '{}'); }
    elsif ($body =~ /"request_id"\s*:\s*"[^"]*badjson/) { reply($c, 200, 'esto no es json'); }
    elsif ($body =~ /"request_id"\s*:\s*"[^"]*list/) { reply($c, 200, slurp("$fixtures/response-list.json")); }
    elsif ($body =~ /"request_id"\s*:\s*"[^"]*fallback/) { reply($c, 200, slurp("$fixtures/response-fallback.json")); }
    elsif ($body =~ /"request_id"\s*:\s*"[^"]*repo/) { reply($c, 200, slurp("$fixtures/response-repo.json")); }
    else { reply($c, 200, slurp("$fixtures/response-dict.json")); }
  }
  else { reply($c, 404, '{"status": "not_found"}'); }
  close $c;
}
