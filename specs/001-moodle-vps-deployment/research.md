# Research: Moodle na VPS de produção

Data da verificação documental: 2026-12-10. As conclusões de compatibilidade foram conferidas nas fontes oficiais disponíveis nessa data; confirmar novamente as versões no momento do build.

## Escolha de versão Moodle

- **Decision**: Usar Moodle 5.3.2 LTS, fixando a release oficial exata (e checksum do pacote) na imagem própria.
- **Rationale**: Em 2026-12-10, 5.3 é a LTS mais recente, lançada em 5/10/2026; o patch 5.3.2 saiu em 7/12/2026. Suporte de segurança está previsto até 1/10/2029. O código deve vir da distribuição/release oficial, e não da imagem de desenvolvimento `moodle-docker`.
- **Alternatives considered**: Moodle 5.2 é estável mas não LTS; 4.5 continua recebendo segurança mas é uma LTS anterior; imagens Moodle de desenvolvimento não são adequadas à produção.
- **Sources**: https://moodledev.io/general/releases/ ; https://moodledev.io/general/releases/5.3 ; https://github.com/moodlehq/moodle-docker

## Requisitos de execução

- **Decision**: PHP 8.4 64-bit sobre Apache; instalar extensões exigidas pelo Moodle, incluindo sodium, definir `max_input_vars >= 5000`, e configurar Apache `DocumentRoot` no diretório `public`.
- **Rationale**: Moodle 5.3 exige PHP >=8.3, suporta 8.4, exige sodium e max_input_vars >=5000. A estrutura nova exige servir o diretório `/public` desde Moodle 5.1. Não usar PHP 8.5 para Moodle 5.3, pois o suporte ainda está em desenvolvimento.
- **Alternatives considered**: PHP 8.3 está suportado, mas 8.4 também está suportado e é a versão maior estável observada; document root antigo exporia caminho incorreto/inadequado.
- **Sources**: https://moodledev.io/general/releases/5.3 ; https://moodledev.io/general/development/policies/php ; https://moodledev.io/docs/5.3/guides/restructure

## Banco e cache

- **Decision**: PostgreSQL 17 em volume dedicado; Redis exclusivo, sem portas publicadas; limitar memória após diagnóstico da VPS e configurar sessões/cache conforme suporte da versão Moodle.
- **Rationale**: Moodle 5.3 elevou o mínimo do PostgreSQL para 17. A instância PostgreSQL 16 existente atende a outra aplicação e não será reutilizada nem alterada. O comportamento de expiração/eviction do Redis deve preservar sessões; validar a configuração escolhida com MoodleDocs e teste de login após reinícios.
- **Alternatives considered**: Reutilizar PostgreSQL 16 é incompatível com Moodle 5.3 e viola isolamento; Redis com política de descarte indiscriminado arrisca invalidar sessões.
- **Sources**: https://moodledev.io/general/releases/5.3 ; https://docs.moodle.org/503/en/Session_handling ; https://docs.moodle.org/405/en/Redis_cache_store

## Cron e instalação

- **Decision**: Instalação idempotente via CLI oficial; conta inicial com senha aleatória gerada no host e guardada em arquivo restrito; serviço Cron usa a mesma imagem, volume de dados e config, chamando `admin/cli/cron.php` a cada minuto em loop serial.
- **Rationale**: CLI é o caminho oficial para instalação automatizada e o cron Moodle deve rodar regularmente, usualmente por minuto. Um único loop serial não inicia nova tarefa se a anterior ainda está em execução. Instalação deve detectar versão já instalada e não reinstalar banco/conta.
- **Alternatives considered**: Disparar cron via web request não é o CLI oficial; cron host duplicaria o processo e aumentaria acoplamento à VPS.
- **Sources**: https://docs.moodle.org/503/en/Command_line_administration ; https://docs.moodle.org/502/en/Cron

## Rede Docker e proxy reverso

- **Decision**: Usar rede externa somente para `moodle-web` (alias `moodle-web`) mais a rede interna do projeto; PostgreSQL, Redis e Cron ficam só na rede interna. Nginx usa alias DNS, sem IP fixo. Forma de resolver novamente o DNS será escolhida após inspecionar a versão e configuração real do Nginx.
- **Rationale**: Compose registra nomes de serviço no DNS da rede; IP muda quando containers são recriados. Redes externas conectam projetos distintos, e rede interna mantém banco/cache isolados. Resolução dinâmica via Nginx depende da versão/resolver; versão instalada ainda desconhecida.
- **Alternatives considered**: IP fixo de container quebra em recriação; adicionar todos os containers à rede do proxy amplia superfície de acesso.
- **Sources**: https://docs.docker.com/compose/how-tos/networking/ ; https://nginx.org/en/docs/http/ngx_http_upstream_module.html ; https://nginx.org/en/docs/http/ngx_http_proxy_module.html

## HTTPS e coexistência

- **Decision**: Reutilizar Certbot e Nginx existentes; somente criar certificado exclusivo depois de confirmar DNS; recarregar Nginx por deploy hook após renovação bem-sucedida, se inspeção confirmar que isso não conflita com a automação atual.
- **Rationale**: Certbot deploy hooks executam após renovação bem-sucedida; não devem ser adicionados globalmente sem inspecionar hooks e container atual. O novo vhost terá arquivo separado, bootstrap HTTP compatível com ausência de certificado e redirect HTTPS somente depois de certificado disponível. Definir `wwwroot` HTTPS e configuração Moodle `sslproxy`/`reverseproxy` conforme os headers e proxy realmente confiáveis.
- **Alternatives considered**: Novo proxy público conflita nas portas 80/443; referenciar cert ainda inexistente impede inicialização; pre/post-hook amplo pode interromper ou alterar a renovação do domínio existente.
- **Sources**: https://eff-certbot.readthedocs.io/en/stable/using.html ; https://docs.moodle.org/401/en/Reverse_proxy_frontend ; https://docs.moodle.org/503/en/Server_cluster

## Backup e restauração

- **Decision**: Usar binário Restic oficial, versão fixada e verificada por checksum, com repositório no Google Drive via rclone (`rclone:videira-drive:moodle-restic`). Autorizar com escopo `drive.file`, proteger a configuração OAuth usada pelo agendamento e guardar a senha Restic fora da VPS. Backup diário, retenção de 30 dias, repositório criptografado, `restic check`, restore isolado e recuperação em até 24 horas. Antes do snapshot, coordenar modo de manutenção/pausa do cron, dump PostgreSQL, Moodledata, configuração sanitizada e manifesto de versão/código/plugins.
- **Rationale**: Restic fornece criptografia no cliente, snapshots, destinos remotos, retenção e verificação sem montar um formato de backup próprio. Uma cópia consistente precisa corresponder ao mesmo estado do banco, Moodledata e código; PostgreSQL `pg_dump` garante snapshot consistente do banco, mas a aplicação deve ser quiescida para coordenar os arquivos. A senha do repositório deve ser armazenada separadamente do backup e ter procedimento de recuperação.
- **Alternatives considered**: Cópia somente na VPS não protege contra perda do host; dump e tar concorrentes podem divergir; MinIO localizado na mesma VPS não é destino externo; comandos de cópia manual exigiriam construir criptografia, retenção, índice e verificação próprios.
- **Sources**: https://restic.readthedocs.io/en/stable/020_installation.html ; https://github.com/restic/restic ; https://docs.moodle.org/404/en/Site_backup ; https://www.postgresql.org/docs/current/app-pgdump.html

## Provisionamento de conta

- **Decision**: Desabilitar autoinscrição pública; usar o fluxo de solicitação já praticado pela igreja e criar/ativar conta Moodle somente após aprovação administrativa. Menores fazem parte do público, mas nenhuma conta/dado de menor pode ser processado até a igreja aprovar salvaguardas de privacidade e autorização responsável. Iniciar sem plugin de aprovação de conta.
- **Rationale**: Moodle 5.3 documenta autoinscrição com confirmação por e-mail, mas não um fluxo nativo de aprovação administrativa antes do primeiro acesso. Criar contas após aprovação garante a regra sem inventar um workflow em plugin/customização antes de isso ser solicitado; e-mail SMTP é uma dependência opcional. Como há menores no público, o rollout fica bloqueado até a igreja estabelecer e aprovar o processo de autorização e privacidade. Esta decisão de implantação não determina base legal nem substitui avaliação da igreja.
- **Alternatives considered**: Autoinscrição permite entrada imediata após confirmação e não cumpre aprovação prévia; plugin ou fluxo customizado acrescenta dependência não validada para a necessidade atual.
- **Sources**: https://docs.moodle.org/503/en/Manage_authentication ; https://docs.moodle.org/503/en/Email-based_self_registration ; https://planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709compilado.htm ; https://www.gov.br/anpd/pt-br/assuntos/noticias/anpd-divulga-enunciado-sobre-o-tratamento-de-dados-pessoais-de-criancas-e-adolescentes
## Capacidade e limites da VPS

- **Decision**: Não fixar limites de CPU/RAM, concorrência ou tamanho máximo de upload antes do diagnóstico de `nproc`, `free`, `df`, containers e consumo. Bloquear implementação se os recursos não suportarem Moodle, PostgreSQL 17, Redis, cron e crescimento de backups.
- **Rationale**: Nenhuma sessão de VPS/SSH ou evidência de capacidade foi fornecida. Supor sizing poderia degradar a aplicação em produção.
- **Alternatives considered**: Valores arbitrários contradizem o requisito de dimensionar pela capacidade real.
- **Sources**: Diagnóstico exigido na especificação; a capacidade não é inferível de documentação pública.

## Plugins

- **Decision**: Lançar com funcionalidades nativas e tema Boost. Custom Certificate, Attendance, Moove e Level Up XP ficam fora da instalação inicial até validar release específica compatível com Moodle 5.3, manutenção e necessidade da igreja.
- **Rationale**: Não foi possível confirmar compatibilidade atual uniforme para os quatro plugins na release alvo. Plugins opcionais aumentam superfície de atualização e risco de indisponibilidade.
- **Alternatives considered**: Instalar por popularidade sem validar a release contraria as exigências de compatibilidade e necessidade.
- **Sources**: https://moodle.org/plugins/block_xp ; https://moodle.org/mod/forum/view.php?id=7163&o=4&p=19&s=100 ; https://moodle.org/mod/forum/view.php?id=741&lang=en_us
