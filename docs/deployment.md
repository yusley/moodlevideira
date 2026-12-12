# Implantação e rollback

Antes de iniciar contêineres, confira o diagnóstico da VPS, DNS, capacidade em horário de pico, rede, renovação TLS, destino Restic e aprovação das salvaguardas de privacidade e autorização responsável. Registre o orçamento aprovado de CPU, memória e armazenamento. A agenda e a autorização para alterar o proxy devem ser confirmadas explicitamente. A janela admite até cinco minutos de indisponibilidade do site principal.

## Orçamento inicial proposto

Para a validação inicial, limitar o conjunto a 2,75 GiB de RAM e 1,25 vCPU: web 1 GiB e 0,50 vCPU, PostgreSQL 1 GiB e 0,40 vCPU, Redis 256 MiB e 0,10 vCPU, cron 512 MiB e 0,25 vCPU. Medir a alimentação dos cursos e o consumo de disco e de backup antes de liberar o uso real. A proposta ainda precisa ser aprovada e validada em uma amostra representativa da carga do site principal.

O Compose atual fica em `/root/familiavideira/docker-compose.yml`. Antes de editar, verifique novamente o checksum da cópia protegida e confira se ela corresponde aos arquivos que serão tocados. A cópia inclui configuração e chaves TLS e deve permanecer acessível somente a `root`.

Use `docker exec familiavideira-nginx-1 nginx -t` antes de recarregar a configuração do Nginx. Se a mudança revertível de arquivos falhar, restaure apenas os arquivos afetados, remova do conjunto ativo apenas o novo vhost introduzido pela mudança e valide novamente antes de recarregar. Se a mudança envolver a rede persistente do Nginx, restaure também a configuração Compose anterior e recrie apenas o serviço Nginx na janela autorizada. Verifique o HTTPS do site principal depois de cada mudança.
