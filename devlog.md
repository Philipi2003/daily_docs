## new entries
// 2026-12-02T11:20:00
Agora o app foi refatorado para ter uma melhor legibilidade para quem está desenvolvendo ele, para quem resolver contribuir também. Foi implementado funções para refatorar e melhorar a legibilidade da aplicação, sem afetar o fluxo anteriormente estabelecido.

## old entries

// 2026-11-30T15:31:00
Agora o app também exibe de forma mais limpa o erro do gemini referente a modelos e tokens, por exemplo.

// 2026-11-30T15:10:00
Agora o app é capaz de gerar novamente o readme, perguntando ao usuário se ele gostou do readme gerado. Em caso de negativa, o app oferece a opção de gerar novamente com um feedback ou cancelar a alteração do readme. O app também agora oferece a opção de salvar os readmes antigos numa pasta old_readme com arquivos no formato YYYYMMDDTHHmmSS_readme.md. Para habilitar a opção de salvar histórico deve ter na pasta o arquivo SAVE_OLD_README.md com o texto "false", para não salvar e "true" para salvar.

// 2026-11-28T18:02:00
Foi criado agora a versão 0.1.0 da aplicação daily_docs, que é um app de terminal para auxiliar o desenvolvedor a escrever seu readme de forma mais autoral, visualmente agradável e ainda assim de forma fácil. O app gera um arquivo chamado devlog.md, que é onde o desenvolvedor vai registrar suas entradas, que irão para a documentação. Também existe um arquivo chamado daily_docs_config.md, dedicado a manter as configurações do programa. Além de também gerar o readme.template.md, que é baseado no Readme Standard e um arquivo chamado prompt, que norteia como a ia terceira deve gerar o readme, em formatação, por exemplo. Ainda não há uma forma de instalar, mas o uso consiste em usar um dart run daily_docs.dart, que já deve executar o código e gerar o readme. Levando em conta que o usuário criou um arquivo chamado AI_MODEL.md, que guarda o nome do modelo do gemini, e API_KEY.md que guarda a apikey do usuário. Essa é só uma versão inicial que irá ser aprofundada, conforme leio o livro de base, Flutter & Dart Cookbook da O'Reilly. Meu nome é Philipi Guedes e ainda não possuo uma liçensa autoral para o projeto. O app é como pretendo consolidar os conhecimentos do livro, junto de outros projetos ao longo da leitura.
