# Contrato operacional da implantação Moodle

## Entradas obrigatórias

Antes de alterar a VPS, o operador deve identificar com acesso administrativo seguro:

- Projeto Compose e serviço Nginx existentes, diretórios e arquivos montados.
- Recursos e arquitetura da VPS, versões de Docker/Compose/Nginx/Certbot, redes e espaço disponível.
- Endereço público esperado e resposta DNS atual para `cursos.familiavideira.com`.
- Configuração atual de renovação e hooks Certbot, sem revelar secrets.
- Destino remoto fora da VPS e credenciais inseridas por canal seguro para o backup.
- Janela de manutenção aprovada (site principal indisponível no máximo 5 minutos).
- Salvaguardas de privacidade e processo de autorização responsável aprovados pela igreja antes de coletar dados de menores.

Segredos devem ser lidos de arquivos de modo restrito, nunca incluídos em argumentos visíveis, logs, commits ou evidências compartilhadas.

## Recursos providos

- `https://cursos.familiavideira.com`: interface web Moodle.
- Rede Docker externa compartilhada: somente serviço web Moodle, por alias estável `moodle-web`, e Nginx.
- Rede interna do Compose: aplicação Moodle, PostgreSQL 17, Redis e cron.
- Volumes persistentes privados: dados PostgreSQL e Moodledata.
- Backups diários: dump, Moodledata, código/configuração e manifesto guardados em snapshots Restic criptografados num destino externo.

Nenhuma porta do PostgreSQL ou Redis será publicada no host ou na Internet. A aplicação principal mantém seus próprios volumes, credenciais, banco, MinIO, webhooks e rotinas de pagamento.

## Pré-condições e comportamento

1. Diagnóstico e verificação de recursos precedem qualquer mutação.
2. Falta de capacidade, DNS incorreto, backup inexistente, incompatibilidade do proxy ou salvaguardas de privacidade/autorização não aprovadas bloqueiam implantação.
3. Não coletar dado nem criar conta de menor antes de a igreja aprovar as salvaguardas aplicáveis.
4. Copiar configuração original antes de editar; validar Nginx; recarregar quando possível.
5. Se a validação falhar, restaurar somente os arquivos Moodle alterados, validar e recarregar configuração conhecida; não remover recursos Docker globais.
6. O Moodle pode ficar indisponível sem impedir inicialização/atendimento do Nginx para o domínio principal.
7. Nenhuma alteração destrutiva ou com indisponibilidade acima do limite autorizado ocorre sem consentimento explícito.

## Critérios de aceitação operacional

- DNS do subdomínio resolve para a VPS antes de solicitar certificado.
- HTTPS apresenta certificado válido para o domínio Moodle e redireciona HTTP quando o certificado estiver instalado.
- `nginx -t` passa antes do reload; domínio principal e certificado existente continuam válidos.
- Login de teste, atividade, upload e persistência após reinício funcionam.
- Banco/Redis estão saudáveis e inacessíveis externamente; cron executa a tarefa CLI.
- Backup diário é verificado e ao menos uma restauração ocorre em Compose/projeto e volumes isolados.
- Resultado de cada verificação é relatado como passou, falhou ou pendente.
