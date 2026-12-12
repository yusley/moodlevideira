# Implantação e rollback

Antes de iniciar contêineres, confira o diagnóstico da VPS, DNS, capacidade em horário de pico, rede, renovação TLS, destino Restic e aprovação das salvaguardas de privacidade e autorização responsável. Registre o orçamento aprovado de CPU, memória e armazenamento. A agenda e a autorização para alterar o proxy devem ser confirmadas explicitamente. A janela admite até cinco minutos de indisponibilidade do site principal.

## Orçamento inicial aprovado para validação

O operador aprovou o teto inicial de 2,75 GiB de RAM e 1,25 vCPU para validação. Web recebe 1 GiB e 0,50 vCPU, PostgreSQL 1 GiB e 0,40 vCPU, Redis 256 MiB e 0,10 vCPU, e cron 512 MiB e 0,25 vCPU. Os valores estão no `.env.example`. Medir o consumo de disco e de backup e validar uma amostra representativa da carga do site principal antes de liberar o uso real.

**Decisão de prontidão** — preparação dos arquivos no Git liberada. A rota HTTP ACME foi validada, o backup para rollback e o repositório Restic externo passaram nas verificações iniciais, e o operador confirmou a aprovação das salvaguardas para menores. A integração com produção aguarda a configuração e o teste da renovação TLS e a autorização da janela de manutenção.

Renovar o certificado do Moodle pela linhagem `cursos.familiavideira.com`, com `renew --cert-name cursos.familiavideira.com` no Certbot existente. Testar com `--dry-run`. Como Certbot roda em contêiner, usar um sinal em volume compartilhado gravável pelo hook de renovação e lido por um comando no host. Recarregar o Nginx somente se o hook sinalizar renovação bem-sucedida e `nginx -t` passar. Evitar montar o socket Docker no Certbot. A configuração e o agendamento atuais do certificado principal devem permanecer intactos.

O Compose atual fica em `/root/familiavideira/docker-compose.yml`. Antes de editar, verifique novamente o checksum da cópia protegida e confira se ela corresponde aos arquivos que serão tocados. A cópia inclui configuração e chaves TLS e deve permanecer acessível somente a `root`.

Use `docker exec familiavideira-nginx-1 nginx -t` antes de recarregar a configuração do Nginx. Se a mudança revertível de arquivos falhar, restaure apenas os arquivos afetados, remova do conjunto ativo apenas o novo vhost introduzido pela mudança e valide novamente antes de recarregar. Se a mudança envolver a rede persistente do Nginx, restaure também a configuração Compose anterior e recrie apenas o serviço Nginx na janela autorizada. Verifique o HTTPS do site principal depois de cada mudança.
