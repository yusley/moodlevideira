# Feature Specification: Moodle na VPS de produção

**Feature Branch**: `001-moodle-vps-deployment`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: Implantar o Moodle para a Família Videira em `cursos.familiavideira.com`, em projeto Docker Compose independente numa VPS que já hospeda `familiavideira.com`, preservando os serviços existentes, com HTTPS, persistência, segurança, backups, recuperação e documentação em português.

## User Scenarios & Testing

### User Story 1 - Preservar e diagnosticar a VPS (Priority: P1)

Como responsável pela infraestrutura, quero conhecer a capacidade e a configuração atual da VPS antes de qualquer alteração, para decidir com evidências se ela pode hospedar o Moodle sem comprometer a aplicação em produção.

**Why this priority**: Uma alteração sem diagnóstico pode interromper o serviço atual ou exceder recursos disponíveis.

**Independent Test**: Conferir um relatório de diagnóstico sem expor segredos e verificar que nenhum serviço ou dado existente foi alterado.

**Acceptance Scenarios**:

1. **Given** uma VPS com serviços existentes, **When** o diagnóstico é executado, **Then** registra sistema, recursos, Docker, containers, redes, volumes, portas, proxy, certificados, DNS e firewall sem imprimir credenciais.
2. **Given** que os recursos disponíveis sejam insuficientes ou haja dependências críticas ausentes, **When** o diagnóstico termina, **Then** a implantação fica bloqueada e o impedimento é relatado antes de qualquer mudança.
3. **Given** que a implantação esteja apta, **When** a mudança for preparada, **Then** as configurações a alterar são copiadas antes da edição e existe uma forma documentada de rollback.

### User Story 2 - Acessar a Escola Videira (Priority: P1)

Como aluno ou professor da igreja, quero acessar a plataforma de cursos por um endereço HTTPS próprio, para participar das atividades sem afetar o site principal.

**Why this priority**: Disponibilizar um ambiente de aprendizagem separado é o objetivo central.

**Independent Test**: Em ambiente implantado, abrir o subdomínio, autenticar um usuário de teste e verificar navegação e persistência após reinício controlado.

**Acceptance Scenarios**:

1. **Given** DNS correto e certificado válido, **When** um usuário acessa o subdomínio, **Then** a conexão é HTTPS e a plataforma apresenta o nome Escola de Formação Cristã — Família Videira.
2. **Given** um aluno ou professor autorizado, **When** ele acessa um curso no qual está inscrito, **Then** consegue consultar atividades e progresso conforme seu papel.
3. **Given** que o Moodle esteja indisponível, **When** o Nginx inicia ou atende o domínio principal, **Then** a falha do Moodle não impede o funcionamento do site principal.

### User Story 3 - Administrar cursos e usuários (Priority: P2)

Como administrador da igreja, quero organizar cursos, categorias, professores, alunos, turmas e inscrições usando recursos adequados do Moodle, para operar a formação cristã sem depender de extensões desnecessárias.

**Why this priority**: A plataforma precisa apoiar a operação cotidiana depois de ficar acessível, inclusive para alunos menores de idade após aprovação das salvaguardas da igreja.

**Independent Test**: Criar um curso de teste, atribuir papéis, inscrever usuário e verificar conclusão e relatório de aprendizagem.

**Acceptance Scenarios**:

1. **Given** uma conta administrativa segura, **When** o administrador configura a plataforma, **Then** pode criar categorias e cursos, atribuir professores e inscrever alunos.
2. **Given** acompanhamento de conclusão habilitado, **When** o aluno completa uma atividade definida, **Then** o progresso é refletido no curso.
3. **Given** um plugin opcional, **When** compatibilidade, manutenção e necessidade não forem comprovadas, **Then** o plugin não é instalado e os recursos nativos são priorizados.
4. **Given** que um candidato a aluno seja menor de 18 anos, **When** a igreja ainda não aprovou o processo de autorização responsável e as regras de privacidade aplicáveis, **Then** nenhum dado desse candidato é coletado e nenhuma conta é criada.

### User Story 4 - Recuperar a plataforma (Priority: P2)

Como responsável pela operação, quero gerar backups consistentes e testar a restauração isoladamente, para recuperar Moodle e seus dados sem tocar nos backups ou serviços atuais.

**Why this priority**: Dados de cursos e usuários precisam ser recuperáveis e a restauração não pode pôr a produção existente em risco.

**Independent Test**: Gerar um backup, validar sua integridade e restaurá-lo em ambiente isolado sem modificar os dados de produção.

**Acceptance Scenarios**:

1. **Given** uma instalação ativa, **When** o backup é executado, **Then** inclui banco, arquivos de usuários, configuração e manifesto de versões/plugins, com data e acesso restrito.
2. **Given** um backup válido, **When** a restauração de teste é feita num ambiente isolado, **Then** os dados de teste são recuperados sem sobrescrever produção ou afetar o sistema atual.
3. **Given** que o backup local seja perdido junto com a VPS, **When** a organização aplica o procedimento documentado, **Then** existe uma cópia externa utilizável e instruções para recuperá-la.

### Edge Cases

- DNS do subdomínio aponta para outro endereço ou ainda não propagou: não solicitar certificado; informar o registro DNS necessário.
- Certificado ainda não existe ou renovação falha: não habilitar uma configuração que impeça o Nginx de iniciar nem substituir certificados do site principal.
- Capacidade, espaço ou memória insuficientes: interromper antes de criar serviços ou alterar o proxy.
- Alias ou rede compartilhada já existem: reutilizar somente após verificar compatibilidade e manter as redes atuais do proxy.
- Moodle, Redis ou PostgreSQL estão indisponíveis: serviço principal continua atendido e falhas ficam diagnosticáveis.
- Atualização falha ou interrompe a inicialização: recuperar a versão e os dados conforme procedimento de rollback, sem remoção de volumes.
- Credenciais SMTP não estão disponíveis: manter correio como pendência explícita sem registrar segredos nem bloquear o uso básico.
- Upload excede o limite permitido: informar limite ao usuário sem corromper arquivo ou curso.

## Clarifications

### Session 2026-12-10

- Q: Qual é o limite aceitável de indisponibilidade do site atual durante a implantação? → A: Até 5 minutos, em janela agendada.
- Q: Como os novos alunos deverão entrar na plataforma? → A: Aprovação administrativa antes do acesso.
- Q: Com que frequência os backups devem ser feitos e por quanto tempo mantidos? → A: Diariamente, 30 dias de retenção e uma cópia externa.
- Q: Em quanto tempo a plataforma deve voltar a funcionar após uma falha que exija restauração de backup? → A: Em até 24 horas.
- Q: A plataforma atenderá menores de 18 anos já no lançamento? → A: Sim, menores de 18 anos serão atendidos desde o lançamento.

## Requirements

### Functional Requirements

- **FR-001**: A implantação MUST diagnosticar a VPS e os serviços atuais antes de qualquer alteração e registrar resultados sem valores de segredos.
- **FR-002**: A implantação MUST parar e relatar limitações críticas de recursos ou pré-requisitos antes de modificar a VPS.
- **FR-003**: A plataforma de aprendizagem MUST operar como serviço independente, com banco de dados e armazenamento persistente próprios.
- **FR-004**: Dados internos de armazenamento e sessão MUST permanecer inacessíveis pela rede pública; somente a interface de aprendizagem pode aceitar acesso público.
- **FR-005**: A instalação MUST coexistir com o serviço principal em `familiavideira.com`, preservando seu funcionamento, pagamentos, webhooks, arquivos e dados.
- **FR-006**: Usuários MUST acessar a plataforma por `https://cursos.familiavideira.com`; solicitações em HTTP MUST ser redirecionadas para HTTPS sem afetar o acesso ao site principal.
- **FR-007**: A configuração que direciona usuários MUST ser copiada antes da alteração, validada antes da ativação e acompanhada de rollback documentado; o site principal MUST permanecer acessível.
- **FR-008**: O certificado do Moodle MUST ser emitido somente depois de confirmar DNS correto e MUST ser independente dos certificados existentes.
- **FR-009**: A aplicação MUST oferecer instalação inicial idempotente, com nome completo “Escola de Formação Cristã — Família Videira”, nome curto “Escola Videira”, idioma Português do Brasil e fuso `America/Rio_Branco`.
- **FR-010**: A plataforma MUST manter cursos, usuários e arquivos após reinicialização dos serviços.
- **FR-011**: As tarefas agendadas da plataforma MUST executar automaticamente e evitar execuções concorrentes duplicadas.
- **FR-012**: A plataforma MUST permitir administração de cursos, categorias, professores, alunos, turmas, grupos, inscrições e conclusão por papéis autorizados.
- **FR-013**: A instalação MUST avaliar plugins sugeridos quanto a compatibilidade, manutenção e necessidade antes de qualquer instalação; conteúdos doutrinários não serão inventados.
- **FR-014**: Backups MUST cobrir banco, dados de usuários, configuração e inventário de versão/plugins, com integridade verificável, retenção de 30 dias e acesso restrito.
- **FR-015**: A recuperação MUST poder ser validada em ambiente isolado sem sobrescrever dados de produção.
- **FR-016**: A operação MUST documentar uma cópia externa dos backups e o procedimento para usá-la em recuperação.
- **FR-017**: Atualização e restauração MUST validar entradas, gerar backup prévio e proteger contra perda de dados.
- **FR-018**: Os procedimentos operacionais fornecidos MUST atuar somente sobre os recursos dedicados à plataforma de aprendizagem e preservar dados e serviços das demais aplicações.
- **FR-019**: Segredos MUST permanecer fora do controle de versão e fora dos logs/documentação; configurações que os contêm terão acesso restrito.
- **FR-020**: A configuração MUST permitir correio transacional quando credenciais SMTP forem fornecidas, sem expor essas credenciais.
- **FR-021**: A documentação final MUST estar em português brasileiro e distinguir verificações realizadas, pendências e resultados não testados.
- **FR-022**: Alterações que possam causar indisponibilidade relevante ou sejam destrutivas MUST aguardar autorização explícita.
- **FR-023**: Alunos deverão solicitar acesso e aguardar aprovação administrativa antes de ingressar na plataforma ou em cursos.
- **FR-024**: A plataforma MUST gerar backups diariamente, manter 30 dias de retenção e manter uma cópia fora da VPS.
- **FR-025**: A janela de manutenção deverá ser agendada e a indisponibilidade do domínio principal não poderá exceder 5 minutos durante a integração.
- **FR-026**: Como menores de 18 anos fazem parte do público inicial, a igreja MUST aprovar regras de privacidade e um processo de autorização responsável antes da coleta de dados ou criação de contas de menores; solicitações só podem ser aprovadas após essa validação e devem coletar apenas dados necessários.

### Key Entities

- **Curso**: unidade de aprendizagem com categoria, atividades e regras de conclusão.
- **Usuário**: aluno, professor ou administrador com identidade, papel e estado de acesso.
- **Inscrição**: vínculo entre usuário e curso, com papel e estado.
- **Atividade**: componente do curso cuja conclusão pode ser acompanhada.
- **Arquivo de curso**: conteúdo enviado ou associado a curso e usuário.
- **Backup**: conjunto identificado por data que relaciona dados, configuração e versões necessárias para recuperação.
- **Instalação**: conjunto lógico Moodle com URL, idioma, fuso, versão e dependências dedicadas.

## Success Criteria

### Measurable Outcomes

- **SC-001**: O diagnóstico e o relatório de prontidão são concluídos antes de qualquer alteração na VPS.
- **SC-002**: Em validação de produção, o domínio principal permanece acessível e seu certificado existente válido antes e depois da mudança.
- **SC-003**: Nenhum usuário externo consegue acessar diretamente dados internos de armazenamento ou sessão; somente a interface pública está acessível.
- **SC-004**: Um usuário de teste autorizado consegue entrar no Moodle por HTTPS e completar uma atividade de curso.
- **SC-005**: Um arquivo enviado continua disponível depois de reinício controlado dos serviços Moodle.
- **SC-006**: Uma cópia de backup passa na verificação de integridade e uma restauração isolada recupera curso e arquivo de teste sem escrita na produção.
- **SC-009**: A plataforma volta a funcionar em até 24 horas após uma falha que exija restauração de backup.
- **SC-010**: Nenhuma conta de menor é criada nem seus dados coletados antes da aprovação documentada do processo de autorização responsável e das regras de privacidade pela igreja.
- **SC-007**: Todos os comandos operacionais documentados se limitam ao projeto Moodle e não afetam recursos da aplicação existente.
- **SC-008**: A entrega identifica explicitamente o resultado de cada verificação requerida como realizada, falha ou pendente.

## Assumptions

- O responsável fornecerá acesso administrativo seguro à VPS e identificará o projeto Compose atual antes da execução de tarefas de implantação.
- A organização controla o DNS de `familiavideira.com` e poderá criar ou corrigir o registro do subdomínio.
- A aplicação atual, seus pagamentos, webhooks, armazenamento e banco permanecem fora do escopo de alteração.
- O primeiro lançamento usará recursos nativos do Moodle; plugins serão opcionais e só serão propostos após avaliação de compatibilidade e necessidade.
- Correio eletrônico é opcional para a instalação inicial e depende do fornecimento seguro de credenciais SMTP.
- O ambiente local deste repositório não representa a VPS de produção; qualquer evidência de produção deverá vir de comandos executados na VPS.
- Solicitações de acesso serão recebidas pelo canal já usado pela igreja; a administração criará contas apenas após aprová-las.
- Menores de 18 anos fazem parte do público inicial, mas a igreja deverá definir e aprovar previamente salvaguardas de privacidade e autorização responsável; nenhum dado de menores será coletado antes disso.
- A versão do Moodle e das dependências será escolhida durante o planejamento com base na compatibilidade oficial vigente.
