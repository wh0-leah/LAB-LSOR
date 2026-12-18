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
- **How:** método + URI + cabeçalhos → código de status (200, 404…) + corpo.
- *(### Visão de peixe — HTTP
- **NGINX num servidor separado (web) na DMZ:** o site fica isolado da rede
  interna (LAN). Se o servidor for invadido, o atacante não alcança a LAN.
- **Server block próprio** (`server_name` da dupla e log exclusivo): separa
  este site de qualquer outro e deixa o log só com o nosso tráfego, o que
  facilitou provar o T10.
- **`location = /api/status`:** devolve um JSON fixo, para checar se o serviço
  está de pé sem depender da página inicial.
- **Página 404 personalizada** (`error_page 404`): o erro mostra a página da
  dupla em vez da tela padrão do NGINX, que revela o software usado.
- **DNAT 203.0.113.1:80 → web:80 no gw:** o `web` tem IP privado e a Internet
  só enxerga o IP público do gw. O DNAT leva o tráfego até ele sem expor a
  rede inteira. O IP de quem acessa é preservado (T10).
- **Imagem lsor-web:** o site e o server block vão dentro da imagem (COPY),
  então qualquer pessoa que baixar a imagem tem o mesmo servidor.)*

## 5W1H — SSH
- **What:** acesso remoto seguro, canal cifrado e autenticado.
- **Who:** cliente SSH e servidor OpenSSH (bastion).
- **When:** na administração dos servidores.
- **Where:** TCP porta 22 (exposta como 2222 no gw).
- **Why:** gerenciar sem expor a rede interna e sem trafegar dados em claro.
- **How:** troca de chaves, verificação da chave do host, autenticação por chave pública.
- *(### Visão de peixe — SSH
- **Bastion na DMZ:** é o único ponto de entrada administrativa.
- **Só chave pública** (`PasswordAuthentication no`): senha pode ser
  adivinhada por força bruta; chave, na prática, não.
- **`PermitRootLogin no` e `AllowUsers`:** ninguém entra como root, e só o
  usuário da dupla pode tentar login.
- **Configuração em `sshd_config.d/`:** fica num arquivo nosso, sem editar o
  arquivo original, o que facilita versionar e reproduzir.
- **Chaves de host geradas no boot** (`ssh-keygen -A`): se fossem embutidas na
  imagem, todo mundo que a baixasse teria as mesmas chaves e poderia se passar
  pelo servidor.
- **Porta 2222 no gw → 22 no bastion:** esconde a porta padrão 22 do lado da
  Internet e reduz ruído de varreduras automáticas.
- **Distribuição das chaves via /shared:** só chaves públicas trafegam. Risco:
  qualquer contêiner do lab escreve nessa pasta e poderia injetar uma chave.
  Em laboratório é aceitável, em produção não.)*

## Decisões
- **Distribuição das chaves SSH:** `admin` e `ext` geram o par no boot e copiam **só a chave pública** para a pasta compartilhada `/shared`; o `bastion` a lê e a coloca em `authorized_keys`. As privadas nunca saem do container. Risco: qualquer container do lab escreve em `/shared` e pode injetar uma chave; aceitável em laboratório, inaceitável em produção.
- **Chaves de host:** `ssh-keygen -A` no boot do bastion, nunca na imagem.
- **Firewall:** FORWARD em DROP; libera ESTABLISHED/RELATED, Internet→web:80, Internet→bastion:22 e LAN→qualquer; DMZ não inicia conexão para a LAN.

## Bônus (8080)
Descomente `gw[bridged]` e `gw[port]` no `lab.conf`. O `gw.startup` identifica a interface bridged (a que recebe IP 172.x do Docker) e o `firewall.sh` cria o DNAT para o `web`. Teste em `http://<IP-do-host>:8080`.

...
