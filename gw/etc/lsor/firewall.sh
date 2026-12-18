# Variaveis vindas do gw.startup: INET DMZ LAN BR
WEB=10.10.1.80; BASTION=10.10.1.22
IPT=iptables

$IPT -F; $IPT -t nat -F
$IPT -P FORWARD DROP

# respostas liberadas
$IPT -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
# Internet -> DMZ: so 80 (web) e 22 (bastion), ja apos o DNAT
$IPT -A FORWARD -i $INET -o $DMZ -d $WEB     -p tcp --dport 80 -j ACCEPT
$IPT -A FORWARD -i $INET -o $DMZ -d $BASTION -p tcp --dport 22 -j ACCEPT
# LAN -> DMZ e LAN -> Internet
$IPT -A FORWARD -i $LAN -j ACCEPT
# DMZ -> LAN: nada (cai no DROP)

# DNAT
$IPT -t nat -A PREROUTING -d 203.0.113.1 -p tcp --dport 80   -j DNAT --to-destination $WEB:80
$IPT -t nat -A PREROUTING -d 203.0.113.1 -p tcp --dport 2222 -j DNAT --to-destination $BASTION:22
# MASQUERADE da LAN pela interface da Internet
$IPT -t nat -A POSTROUTING -s 10.10.2.0/24 -o $INET -j MASQUERADE

# BONUS: porta 8080 do host chega pela interface bridged
if [ -n "$BR" ]; then
  $IPT -t nat -A PREROUTING -i $BR -p tcp --dport 80 -j DNAT --to-destination $WEB:80
  $IPT -A FORWARD -i $BR -o $DMZ -d $WEB -p tcp --dport 80 -j ACCEPT
fi
