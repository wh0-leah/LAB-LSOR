#!/bin/bash
# Uso: ./configurar.sh <docker_user> <ssh_user> <dupla> "<integrante1>" "<integrante2>"
[ $# -eq 5 ] || { echo "uso: $0 docker_user ssh_user dupla 'Nome 1' 'Nome 2'"; exit 1; }
for f in $(grep -rl '__[A-Z_0-9]*__' --exclude=configurar.sh --exclude-dir=.git .); do
  sed -i -e "s|wh0leah|$1|g" -e "s|leah|$2|g" -e "s|sarah2leah|$3|g" \
         -e "s|Evelin Leah|$4|g" -e "s|Sarah Oliveira|$5|g" "$f"
done
echo "Pronto. Revise o README e faca commit."
