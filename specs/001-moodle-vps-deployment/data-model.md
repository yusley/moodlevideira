# Modelo de dados e recursos

Este modelo descreve os dados relevantes à implantação e aos testes; cursos, usuários e atividades permanecem entidades geridas pelo próprio Moodle.

## Entidades

### Instalação

- **Identificador**: nome Compose exclusivo `moodle`.
- **Atributos**: domínio `cursos.familiavideira.com`; URL HTTPS; versão Moodle `5.3.2`; idioma padrão `pt_br`; fuso horário `America/Rio_Branco`; estado (planejada, bloqueada, pronta, instalada, degradada).
- **Restrições**: só passa a instalada após DNS, saúde dos serviços, proxy e certificado validados; banco e cache sem publicação de portas.

### Usuário

- **Atributos**: identidade de login, papel (administrador, professor, aluno), estado de acesso (solicitado, aprovado, suspenso), cursos inscritos.
- **Restrições para menores**: não guardar data de nascimento ou dados do responsável como padrão; nenhum dado de menor deve ser coletado e nenhuma conta criada antes da aprovação documentada das salvaguardas pela igreja.
- **Restrições**: alunos aguardam aprovação administrativa; credenciais iniciais aleatórias não são registradas em logs; senhas não aparecem na documentação.

### Curso e atividade

- **Curso**: nome, categoria, estado de publicação, professores, alunos e regras de conclusão.
- **Atividade**: curso, tipo, condição de conclusão e resultado do aluno.
- **Restrições**: dados e progresso persistem após recriação dos containers; conteúdos doutrinários são fornecidos pela igreja.

### Arquivo Moodledata

- **Atributos**: identificador, proprietário lógico, curso associado, caminho interno, tamanho, data de envio.
- **Restrições**: armazenado fora da raiz web pública; limite de upload definido após diagnóstico e configuração correspondente no proxy/PHP/Moodle.

### Configuração de implantação

- **Atributos**: Compose do Moodle, Dockerfile, configuração Apache/PHP, vhost Moodle, referências a secrets, versões e digests de imagens.
- **Restrições**: configuração original do proxy copiada antes da mudança; secrets no host com permissão restrita; arquivos existentes do domínio principal preservados.

### Backup

- **Atributos**: data/hora UTC, versão Moodle, digest da imagem, versão PostgreSQL, manifesto de plugins, dump PostgreSQL, arquivo Moodledata, configuração sanitizada, checksum, destino e estado de envio.
- **Restrições**: conjunto consistente; execução diária; retenção de 30 dias; cópia fora da VPS; checksum validado; restauração isolada antes de apagar staging temporário.

## Relações

- Uma Instalação contém Cursos, Usuários, Configuração e vários Backups.
- Um Curso possui Atividades e relaciona-se com Usuários por Inscrição e papel.
- Arquivos de cursos pertencem ao armazenamento persistente Moodledata.
- Cada Backup representa um estado coordenado da Instalação e seus dados no mesmo período.
