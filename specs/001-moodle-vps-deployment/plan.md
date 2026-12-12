# Implementation Plan: Moodle na VPS de produção

**Branch**: `001-moodle-vps-deployment` | **Date**: 2026-12-10 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification at `specs/001-moodle-vps-deployment/spec.md`.

## Summary

Preparar uma implantação independente do Moodle 5.3 LTS para `cursos.familiavideira.com`, coexistindo com a aplicação existente. A primeira etapa operacional é um diagnóstico sem mutações; capacidade real, versão do Nginx, DNS, Certbot e disponibilidade de armazenamento remoto ainda não foram verificados. Se os gates de prontidão passarem, construir imagem própria com código oficial fixado em Moodle 5.3.2, PHP 8.4 e PostgreSQL 17 dedicado, Redis interno, dados persistentes e cron de minuto em minuto. Integrar somente o serviço web à rede externa já usada pelo Nginx, validar configuração e preservar rollback. Adotar backup diário, retenção de 30 dias, destino externo configurado antes de produção e recuperação em até 24 horas.

## Technical Context

**Language/Version**: PHP 8.4 (64-bit), versão suportada pelo Moodle 5.3; scripts PowerShell para apoio local e shell POSIX para operação Linux.

**Primary Dependencies**: Moodle 5.3.2 LTS (versão oficial mais recente observada em 2026-12-10); imagem oficial `php:8.4-apache` fixada por digest; PostgreSQL 17; Redis e Restic com versões estáveis fixadas; Docker Engine e Compose V2 instalados na VPS. Confirmar e fixar tags/digests no build.

**Storage**: Volume dedicado do PostgreSQL Moodle; volume Moodledata fora da raiz pública; arquivos de configuração protegidos; backups compactados e enviados a destino fora da VPS.

**Testing**: `docker compose config`, build da imagem, healthchecks, CLI Moodle, teste funcional HTTPS, validação `nginx -t`, renovação simulada do Certbot quando suportada, verificação de integridade e restauração em projeto/volumes isolados. Regressão do site atual e suas dependências precisa de validação na VPS.

**Target Platform**: VPS Linux existente; distribuição, arquitetura, capacidade e versões instaladas **NEEDS DIAGNOSTIC** antes de dimensionar ou implantar.

**Project Type**: Serviço Moodle conteinerizado com proxy reverso existente.

**Performance Goals**: Sem metas numéricas de concorrência fornecidas. A capacidade será medida na VPS e a alocação dos containers limitada ao orçamento aprovado após diagnóstico.

**Constraints**: Site principal com no máximo 5 minutos de indisponibilidade em janela agendada; nenhum banco/cache publicado; sem alterar credenciais ou recursos da aplicação existente; não usar `latest`; validar e copiar configurações antes de editar; não iniciar se DNS, espaço, RAM, CPU, backup, compatibilidade do proxy ou processo de autorização/privacidade de menores forem insuficientes; operações destrutivas e indisponibilidade relevante exigem autorização.

**Scale/Scope**: Uma instalação de Moodle, domínio próprio, banco isolado, cache isolado, cron, backup e documentação. Número de usuários, cursos, volume de arquivos e recursos da VPS são desconhecidos e devem ser medidos/estimados antes do dimensionamento final.

## Constitution Check

O arquivo `.specify/memory/constitution.md` ainda contém somente placeholders do template; não há princípios ratificados para avaliar. Os gates aplicáveis vêm das restrições explícitas da especificação:

- **Preservação**: passar apenas com Compose independente e sem mutações em containers, volumes, redes ou dados existentes fora das necessárias e autorizadas para o Nginx.
- **Segurança**: sem segredos em logs/repositório, sem portas públicas para banco/cache e Moodledata não público.
- **Prontidão**: diagnóstico de capacidade, DNS, proxy/Certbot, rede e backups antes da implantação. Falha crítica bloqueia a mudança.
- **Privacidade de menores**: não coletar dado nem criar conta de menor antes de a igreja aprovar salvaguardas de privacidade e autorização responsável.
- **Mudança reversível**: cópia protegida de configuração e plano de rollback antes de tocar no Nginx; validar com `nginx -t`; preferir reload.
- **Integridade**: backup diário com quiescência coordenada e teste de recuperação isolada antes da entrada em produção.

**Gate pré-pesquisa**: PASS condicionado à execução dos gates acima; nenhum acesso à VPS ou resultado de diagnóstico está disponível neste workspace. **Gate pré-implantação**: BLOCKED até diagnóstico real, validação de destino externo para backups e aprovação documentada do processo de privacidade/autorização para menores.

## Project Structure

### Documentation (this feature)

```text
specs/001-moodle-vps-deployment/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── deployment-contract.md
├── checklists/
│   └── requirements.md
└── tasks.md
```

### Source Code (VPS project root: `/opt/moodle`, paths provisional until VPS inspection)

```text
/opt/moodle/
├── docker-compose.yml
├── .env                 # generated on host, mode 0600; never committed
├── .env.example
├── .gitignore
├── .dockerignore
├── Makefile
├── README.md
├── moodle/
│   ├── Dockerfile
│   ├── config.php
│   ├── php.ini
│   ├── apache.conf
│   └── entrypoint.sh
├── scripts/
│   ├── install.sh
│   ├── backup.sh
│   ├── restore.sh
│   ├── update.sh
│   └── healthcheck.sh
├── deploy/nginx/
│   ├── bootstrap.conf
│   └── cursos.familiavideira.com.conf
├── bin/restic           # binário oficial fixado e verificado por checksum
├── backups/             # staging local restrito; remover cópia local após snapshot remoto validado
└── docs/
    ├── architecture.md
    ├── deployment.md
    ├── maintenance.md
    ├── disaster-recovery.md
    ├── quickstart.md
    └── validation-results.md
```

**Structure Decision**: O repositório Git é a origem dos arquivos de implantação e dos artefatos de planejamento. Na VPS, manter o checkout do Git separado de `/opt/moodle` e publicar nesse diretório somente arquivos versionados de um commit identificado, após os gates aplicáveis. Manter `.env`, configuração OAuth, senha Restic, binários instalados e backups fora do Git. O guia canônico fica em `specs/001-moodle-vps-deployment/quickstart.md` e é publicado como `/opt/moodle/docs/quickstart.md`.

## Complexity Tracking

Sem violações da constituição ratificada; ela não foi preenchida. Componentes separados são exigidos pelo isolamento e persistência (web, DB, Redis, cron). Plugins Moodle e infraestrutura externa de observabilidade não serão adicionados sem necessidade comprovada.
