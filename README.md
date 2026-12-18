# Laboratório HTTP e SSH — sarah2leah

**Integrantes:** Evelin Leah e Sarah Oliveira

## Endereçamento
| Dispositivo | Interface → domínio | Endereço | Rota padrão | Imagem |
|---|---|---|---|---|
| ext | eth0 → inet | 203.0.113.50/24 | não tem | wh0leah/lsor-tools:1.0 |
| gw | eth0 → inet | 203.0.113.1/24 | (bônus: bridged) | kathara/base |
| gw | eth1 → dmz | 10.10.1.1/24 | | |
| gw | eth2 → lan | 10.10.2.1/24 | | |
| web | eth0 → dmz | 10.10.1.80/24 | via 10.10.1.1 | wh0leah/lsor-web:1.0 |
| bastion | eth0 → dmz | 10.10.1.22/24 | via 10.10.1.1 | kathara/base |
| admin | eth0 → lan | 10.10.2.10/24 | via 10.10.2.1 | wh0leah/lsor-tools:1.0 |

## Imagens no Docker Hub
- https://hub.docker.com/r/wh0leah/lsor-web
- https://hub.docker.com/r/wh0leah/lsor-tools

## Como executar
```bash
git clone <URL-do-repositorio> && cd <repo>
kathara lstart
```
## Como rodar os testes
```bash
kathara connect admin      # bash /shared/internos.sh
kathara connect ext        # bash /shared/externos.sh
kathara connect web        # T10: grep 203.0.113.50 /var/log/nginx/sarah2leah-access.log | tail
```
Evidências: saídas dos scripts, `.pcap` e NMAP em `evidencias/` (copie de `shared/`).
Captura no gw: `tcpdump -i any -nn -w /shared/http-ssh.pcap 'tcp port 80 or tcp port 22 or tcp port 2222'`

## 5W1H — HTTP
- **What:** protocolo de requisição/resposta para transferir hipertexto, em texto claro.
- **Who:** cliente (navegador/curl) e servidor (NGINX).
- **When:** a cada requisição; sem estado entre elas.
- **Where:** TCP porta 80 (443 com TLS).
- **Why:** publicar conteúdo de forma padronizada.
- **How:** método + URI + cabeçalhos → código de status (200, 404…) + corpo. *(complete com a visão de peixe: server block, DNAT)*

## 5W1H — SSH
- **What:** acesso remoto seguro, canal cifrado e autenticado.
- **Who:** cliente SSH e servidor OpenSSH (bastion).
- **When:** na administração dos servidores.
- **Where:** TCP porta 22 (exposta como 2222 no gw).
- **Why:** gerenciar sem expor a rede interna e sem trafegar dados em claro.
- **How:** troca de chaves, verificação da chave do host, autenticação por chave pública. *(complete: PermitRootLogin no, AllowUsers, sshd_config.d)*

## Decisões
- **Distribuição das chaves SSH:** `admin` e `ext` geram o par no boot e copiam **só a chave pública** para a pasta compartilhada `/shared`; o `bastion` a lê e a coloca em `authorized_keys`. As privadas nunca saem do container. Risco: qualquer container do lab escreve em `/shared` e pode injetar uma chave; aceitável em laboratório, inaceitável em produção.
- **Chaves de host:** `ssh-keygen -A` no boot do bastion, nunca na imagem.
- **Firewall:** FORWARD em DROP; libera ESTABLISHED/RELATED, Internet→web:80, Internet→bastion:22 e LAN→qualquer; DMZ não inicia conexão para a LAN.

## Bônus (8080)
Descomente `gw[bridged]` e `gw[port]` no `lab.conf`. O `gw.startup` identifica a interface bridged (a que recebe IP 172.x do Docker) e o `firewall.sh` cria o DNAT para o `web`. Teste em `http://<IP-do-host>:8080`.

...
