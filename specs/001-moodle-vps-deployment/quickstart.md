# Validação rápida da implantação Moodle

Este guia é para a futura VPS. Nada abaixo foi executado neste repositório. Não rode os comandos de mutação até o diagnóstico, backup de configurações e janela autorizada estarem concluídos.

## 1. Diagnóstico somente leitura

Na VPS, registrar sem valores de ambiente/segredos:

```sh
uname -a
cat /etc/os-release
nproc
free -h
df -h
docker version
docker compose version
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
docker stats --no-stream
docker network ls
docker volume ls
ss -tulpn
```

Inspecionar ainda o projeto Compose existente, mounts e redes do Nginx, arquivos carregados, versão/configuração do Nginx, Certbot, certificados, hooks de renovação, DNS do subdomínio e firewall. Não imprimir `docker inspect` completo nem arquivos `.env`.

**Esperado**: relatório completo e sem segredos. Se recurso, espaço, arquitetura ou dependência for incompatível, parar e documentar o bloqueio.

## 2. Pré-requisitos externos

- Configurar DNS A (e AAAA somente se IPv6 estiver servido) para o IP público correto.
- Provisionar o remoto Google Drive `videira-drive` via `rclone config` com escopo `drive.file`. Para autorizar a VPS sem navegador, executar no Windows o comando `rclone authorize` exibido pelo assistente e colar o resultado diretamente no PuTTY. Proteger o arquivo de configuração OAuth e verificar espaço disponível com `rclone about videira-drive:`. O repositório Restic será `rclone:videira-drive:moodle-restic`.
- Aprovar janela de manutenção com indisponibilidade do domínio principal até 5 minutos.
- Confirmar backup recuperável das configurações que serão tocadas.

**Esperado**: resolução DNS para o IP público da VPS; destino remoto testado sem expor credenciais; arquivos originais preservados.

## 3. Validar imagem/Compose antes de subir

No futuro diretório `/opt/moodle`:

```sh
docker compose config --quiet
docker compose build --pull moodle
```

**Esperado**: Compose válido, imagens-base fixadas por digest e release oficial/hash Moodle verificados; nenhuma imagem `latest`.

## 4. Instalação e estado saudável

```sh
make install
make up
make status
make healthcheck
```

**Esperado**: instalação idempotente; web, PostgreSQL 17 e Redis saudáveis; cron executa CLI Moodle; nenhum banco/cache publicado no host; Moodledata e banco em volumes dedicados. A senha admin é aleatória e recuperada somente por procedimento local protegido documentado.

## 5. Proxy e HTTPS

Antes de editar, copiar configurações atuais do Nginx/Certbot e registrar caminho/checksum. Validar a configuração gerada em ambiente do Nginx existente:

```sh
nginx -t
```

Depois da mudança controlada, recarregar Nginx e verificar:

```sh
curl -fsSI https://cursos.familiavideira.com/
curl -sSI http://cursos.familiavideira.com/
curl -fsSI https://familiavideira.com/
```

**Esperado**: HTTPS do Moodle com certificado válido; HTTP redirecionado a HTTPS; domínio principal acessível e certificado inalterado. Se DNS não estiver correto ou não houver certificado, não instalar vhost que dependa do arquivo inexistente.

## 6. Jornada de usuário e persistência

1. Entrar com conta administrativa usando canal privado.
2. Confirmar nome, Português do Brasil e fuso `America/Rio_Branco`.
3. Criar curso de teste e atividade; simular solicitação adulta aprovada pelo canal da igreja, então criar e inscrever o aluno.
4. Usar somente identidade sintética para o teste de menor; até haver aprovação documentada das salvaguardas, verificar que não se coleta dado nem se cria conta; depois, validar aprovação e provisionamento conforme a política aprovada.
5. Concluir atividade e confirmar progresso; enviar arquivo permitido.
6. Reiniciar somente projeto Moodle e confirmar curso, progresso e arquivo.

**Esperado**: dados e acesso adulto persistem; usuário sem aprovação não ganha acesso; dados de menor não são processados antes da aprovação documentada das salvaguardas.

## 7. Backup e recuperação isolada

```sh
make backup
make restore
```

`make restore` deve exigir identificação do backup e destino claramente isolado; nunca apontar para volumes de produção. Confirmar checksum, curso e arquivo restaurados, depois descartar ambiente isolado conforme procedimento específico.

**Esperado**: backup diário com retenção 30 dias em destino remoto; conjunto consistente de banco, Moodledata e código/manifesto; restauração isolada sem escrita no Moodle de produção e recuperação dentro da meta de 24 horas.

## 8. Regressão e rollback

- Repetir teste de domínio principal, TLS, proxy e serviços financeiros apenas em leitura; não realizar transação real.
- Simular indisponibilidade do serviço Moodle e confirmar Nginx e site principal continuam operando.
- Em falha do vhost, restaurar somente backup das configurações alteradas, executar `nginx -t` e recarregar. Não executar `docker compose down -v` nem limpeza global.

Registrar cada critério como aprovado, falhou ou pendente; não inferir aprovação sem evidência.
