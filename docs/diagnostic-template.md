# Diagnóstico da VPS

Registre a data UTC, distribuição, arquitetura, vCPUs, memória total e disponível, swap e espaço no sistema de arquivos de `/opt`. Registre as versões Docker, Compose, Nginx e Certbot, a lista de contêineres, a amostra de uso de recursos, redes, volumes, portas e firewall.

Identifique os arquivos Compose e caminhos montados no Nginx, a rede atual, os nomes cobertos pelo TLS, a expiração, o método e o agendamento de renovação. Registre as respostas DNS, o resultado do teste HTTP ACME e a evidência do backup protegido antes da alteração.

Use estatísticas e campos de inspeção selecionados. Omita variáveis de ambiente, credenciais, chaves privadas, tokens OAuth e conteúdo integral de configurações com segredos. Registre como bloqueio qualquer capacidade insuficiente, DNS incorreto, dependência incompatível, falta de backup verificável ou pré-requisito operacional pendente.
