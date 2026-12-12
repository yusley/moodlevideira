# Arquitetura

O projeto Compose `moodle` tem quatro serviços. O Nginx existente atende HTTPS e encaminha apenas `cursos.familiavideira.com` ao alias `moodle-web` na rede externa `moodle_proxy`. O serviço web é o único componente Moodle nessa rede. O site principal continua no projeto `familiavideira`.

O Moodle web e o cron usam a mesma imagem e o volume persistente Moodledata, fora da raiz pública. A rede interna liga esses serviços ao PostgreSQL 17, com volume próprio, e ao Redis autenticado. PostgreSQL e Redis não têm portas publicadas. O backup segue para o Google Drive em snapshots criptografados pelo Restic. Consulte o [contrato operacional](../specs/001-moodle-vps-deployment/contracts/deployment-contract.md) no checkout.
