#!/bin/bash
# Roda no ext:  bash /hostlab/testes/externos.sh
U=leah; D=sarah2leah
SSHO="-o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 -o LogLevel=ERROR"
r(){ if [ "$2" = 0 ]; then echo "$1 OK - $3"; else echo "$1 FALHOU - $3"; fi; }

out=$(curl -s -w '\n%{http_code}' http://203.0.113.1/)
[ "$(echo "$out" | tail -1)" = 200 ] && echo "$out" | grep -q "$D"; r T6 $? "mesma pagina do T1 via DNAT"

out=$(ssh $SSHO -p 2222 $U@203.0.113.1 hostname 2>&1)
[ "$out" = bastion ]; r T7 $? "hostname='$out'"

ports=$(nmap -Pn -p- 203.0.113.1 | awk '/open/{split($1,a,"/");print a[1]}' | sort -n | tr '\n' ' ')
[ "$ports" = "80 2222 " ]; r T8 $? "portas abertas: $ports"

ping -c 2 -W 2 10.10.1.80 >/dev/null 2>&1; [ $? -ne 0 ]; r T9 $? "10.10.1.80 inalcancavel da Internet"

echo "T10: rode no web ->  grep 203.0.113.50 /var/log/nginx/sarah2leah-access.log | tail -3"
