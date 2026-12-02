# daily_docs

<!-- DAILYDOCS:LANG_SWITCHER_START -->
[![en](https://img.shields.io/badge/lang-en-red.svg)](README.md)
[![pt-br](https://img.shields.io/badge/lang-pt--br-green.svg)](README.pt-BR.md)

> Leia em outros idiomas: [English](README.md), [Português do Brasil](README.pt-BR.md).
<!-- DAILYDOCS:LANG_SWITCHER_END -->

Uma aplicação de terminal projetada para auxiliar desenvolvedores a criar arquivos README estruturados, visualmente agradáveis e com foco autoral.

<!-- DAILYDOCS:BADGES_START -->
<!-- Badges will be generated here -->
<!-- DAILYDOCS:BADGES_END -->

## Table of Contents

- [Background](#background)
- [Install](#install)
- [Usage](#usage)
- [Recent Progress](#recent-progress)
- [API](#api)
- [Contributing](#contributing)
- [License](#license)

## Background

O `daily_docs` é uma ferramenta de linha de comando (CLI) que automatiza a geração e manutenção da documentação de projetos. Utilizando um arquivo local `devlog.md` para rastrear o progresso e um `daily_docs_config.md` para configurações, ele garante uma documentação de projeto consistente alinhada ao formato Standard Readme. A ferramenta se integra a modelos de IA para auxiliar na criação de rascunhos de conteúdo com base em templates de projetos e nos registros de desenvolvimento.

## Install

Atualmente, não há um pacote de instalação formal. O projeto destina-se a ser executado diretamente por meio do SDK do Dart:

```bash
# Certifique-se de que você possui o SDK do Dart instalado
dart run daily_docs.dart
```

## Usage

Para usar o `daily_docs`, certifique-se de que os seguintes arquivos de configuração estão presentes no diretório do seu projeto:

1. `AI_MODEL.md`: Contém o nome do modelo do Gemini a ser utilizado.
2. `API_KEY.md`: Contém sua chave de API válida.
3. `devlog.md`: Registra suas entradas de desenvolvimento.
4. `daily_docs_config.md`: Configuração específica da ferramenta para o projeto.
5. `SAVE_OLD_README.md`: Arquivo de configuração opcional para gerenciar o backup histórico de READMEs. Defina o conteúdo do texto como `true` para habilitar o salvamento de READMEs antigos em um diretório `old_readme` no formato `YYYYMMDDTHHmmSS_readme.md`, ou `false` para desabilitar.

A execução do comando processará os registros, atualizará o seu `README.md` com base no `readme.template.md` e nas instruções da IA fornecidas, e perguntará ao usuário se ele gostou do README gerado. Em caso de negativa, o aplicativo oferece a opção de gerar novamente com um feedback ou cancelar a alteração. O app também exibe de forma mais limpa erros da API do Gemini referentes a modelos e tokens.

## Recent Progress

<!-- DAILYDOCS:PROGRESS_START -->
- **2026-12-02**: Realizada a refatoração da aplicação para aprimorar a legibilidade do código para desenvolvedores e contribuidores. Implementação de funções internas de otimização estrutural sem alteração no fluxo funcional previamente estabelecido.
- **2026-11-30**: Adicionada exibição mais limpa de erros da API do Gemini referentes a modelos e tokens. Implementada a capacidade de gerar novamente o README com base em feedback do usuário ou cancelar alterações. Adicionada a opção de backup histórico de READMEs na pasta `old_readme`, gerenciada pelo arquivo `SAVE_OLD_README.md`.
- **2026-11-28**: Lançada a versão 0.1.0. Implementada a lógica de geração de README via terminal, suporte a arquivos de configuração (`daily_docs_config.md`) e templates (`readme.template.md`). Estabelecido o fluxo de documentação assistida por IA através do `devlog.md`.
<!-- DAILYDOCS:PROGRESS_END -->

## API

O `daily_docs` depende de arquivos de configuração externos para ditar seu comportamento:

- `devlog.md`: Armazena as entradas cronológicas de desenvolvimento.
- `daily_docs_config.md`: Define o comportamento e as preferências da ferramenta.
- `readme.template.md`: Define a estrutura da documentação gerada.
- `prompt`: Contém instruções para o modelo de IA interpretar e formatar o conteúdo do README.
- `SAVE_OLD_README.md`: Controla o salvamento do histórico de READMEs (`true` ou `false`).

## Contributing

PRs aceitos. Sinta-se à vontade para participar! Consulte CONTRIBUTING.md para obter detalhes.

## License

Copyright © 2026 Philipi Guedes. Todos os direitos reservados.