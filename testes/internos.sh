#!/bin/bash
# Roda no admin:  bash /hostlab/testes/internos.sh
U=leah; D=sarah2leah
SSHO="-o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 -o LogLevel=ERROR"
r(){ if [ "$2" = 0 ]; then echo "$1 OK - $3"; else echo "$1 FALHOU - $3"; fi; }

out=$(curl -s -w '\n%{http_code}' http://10.10.1.80/)
[ "$(echo "$out" | tail -1)" = 200 ] && echo "$out" | grep -q "$D"; r T1 $? "200 e pagina da dupla"

out=$(curl -s http://10.10.1.80/api/status)
echo "$out" | grep -q '"status":"ok"'; r T2 $? "JSON: $out"

out=$(curl -s -w '\n%{http_code}' http://10.10.1.80/nao-existe)
[ "$(echo "$out" | tail -1)" = 404 ] && echo "$out" | grep -q "404 -"; r T3 $? "404 personalizado"

out=$(ssh $SSHO $U@10.10.1.22 hostname 2>&1)
[ "$out" = bastion ]; r T4 $? "hostname='$out'"

out=$(ssh $SSHO -o PubkeyAuthentication=no $U@10.10.1.22 hostname 2>&1)
echo "$out" | grep -q "Permission denied (publickey)"; r T5 $? "$(echo "$out" | tail -1)"
