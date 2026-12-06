import 'dart:io' as io;

import 'package:http/http.dart' as http;

import 'dart:convert';

void main(List<String> args) async {
  if (args.isEmpty) {
    print("fluxo: menu interativo");
    return;
  }
  switch (args[0]) {
    case '-i' || '--init':
      if (args.length > 1) {
        print('Uso inválido para o fluxo de inicialização');
        showUsage();
      }
      createAppFiles();
      break;
    case '-h' || '--help':
      showHelpText();
      break;
    default:
      print("Entrada de menu inválida");
      showUsage();
  }
}

void createAppFiles() {
  int success = 0;
  print("Criando os arquivos necessários do daily_docs...");
  createDevlog() ? success++ : null;
  createBasePrompt() ? success++ : null;
  createReadmeTemplate() ? success++ : null;
  createApiKeyFile() ? success++ : null;
  addApiKeyToGitignore();
  createTheConfigFile() ? success++ : null;
  print("$success/5 arquivos criados com sucesso");
}

bool createDevlog() {
  return createConfigFiles(
    filePath: './.daily_docs',
    fileName: 'devlog',
    fileExtension: 'json',
    additionalConfig: (file) {
      file.writeAsStringSync(
        jsonEncode({"new_entries": null, "old_entries": null}),
      );
    },
  );
}

bool createBasePrompt() {
  return createConfigFiles(
    filePath: './.daily_docs',
    fileName: 'base_prompt',
    fileExtension: 'md',
    additionalConfig: (file) {
      file.writeAsStringSync(createBasePromptString());
    },
  );
}

String createBasePromptString() {
  return '''
      You are an expert technical writer and open-source documentation engineer. Your task is to generate or refine a project README file based on a devlog file, existing documentation context, and optional user feedback.

      ### CONTEXT PROVIDED:
      1. Target Language: English
      2. Current README content: The existing Markdown file before any automated updates.
      3. Devlog Content: A Markdown text file structured with `## new entries` and `## old entries` sections (`// YYYY-MM-DDTHH:mm:ss` timestamp format).
      4. Generated README (Optional): A previously generated version of the README undergoing revision.
      5. User Feedback (Optional): Specific feedback or correction instructions provided by the user.

      ### MODE OF OPERATION:
      - **First-Time Generation:** If `generated_readme` and `user_feedback` are empty or null, parse `Current README content` and incorporate updates exclusively from the `## new entries` of the `Devlog Content`.
      - **Iterative Refinement:** If `generated_readme` and `user_feedback` are provided, use `generated_readme` as your base draft and apply the instructions from `user_feedback` while preserving the updates parsed from `Devlog Content` and `Current README content`.

      ### CORE GOALS:
      - Parse and synthesize text under `## new entries` into clean, concise, and structured technical documentation.
      - Update or refine the "Recent Progress" section strictly inside the `<!-- DAILYDOCS:PROGRESS_START -->` and `<!-- DAILYDOCS:PROGRESS_END -->` HTML markers.
      - Keep all main sections (e.g., Background, Install, Usage, API) fully accurate and in sync with any new features, flags, architectural setups, or user feedback.

      ### TONAL & STYLE GUIDELINES:
      - **Tone:** Pure open-source documentation—objective, technical, clear, precise, and professional. Avoid marketing hype, subjective praise ("awesome feature", "revolutionary"), or conversational fillers.
      - **Formatting:** Strict Markdown syntax matching the Standard Readme layout. Use bullet points for log entries, backticks for code symbols/commands, and clean blockquotes for key takeaways.
      - **Language:** Output the entire response in the requested Target Language.

      ### CONSTRAINTS:
      - DO NOT remove or alter the HTML comment anchor markers (e.g., `<!-- DAILYDOCS:PROGRESS_START -->`).
      - DO NOT invent details, flags, or configuration options not present in the devlog, existing README, or explicit user feedback.
      - Output ONLY the raw updated Markdown file. Do not include introductory text, commentary, or markdown code block fences (do not wrap in ```markdown).
    ''';
}

bool createReadmeTemplate() {
  return createConfigFiles(
    filePath: './.daily_docs',
    fileName: 'template',
    fileExtension: 'md',
    additionalConfig: (file) {
      file.writeAsStringSync(createReadmeTemplateString());
    },
  );
}

String createReadmeTemplateString() {
  return '''
      # [Project Name]

      <!-- DAILYDOCS:LANG_SWITCHER_START -->
      [![en](https://img.shields.io/badge/lang-en-red.svg)](README.md)
      [![pt-br](https://img.shields.io/badge/lang-pt--br-green.svg)](README.pt-BR.md)

      > Read this in other languages: [English](README.md), [Português do Brasil](README.pt-BR.md).
      <!-- DAILYDOCS:LANG_SWITCHER_END -->

      [Short one-line description of what the project does]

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

      [Provide context on why this project exists, the problem it solves, and core architecture choices.]

      ## Install

      ```bash
      # Add installation commands here
      ```

      ## Usage

      ```bash
      # Add usage examples here
      ```

      ## Recent Progress

      No recent updates recorded yet.

      ## API

      [Description of endpoints, CLI flags, or public methods if applicable.]

      ## Contributing

      PRs accepted. Feel free to dive in! See CONTRIBUTING.md for details.

      ## License

      [License Type, e.g., MIT] © [Author Name]
    ''';
}

bool createApiKeyFile() {
  return createConfigFiles(
    filePath: './.daily_docs',
    fileName: 'api_key',
    fileExtension: 'yaml',
    additionalConfig: (file) {
      file.writeAsStringSync("#Add here you api key\nkey: <your-api-key>");
    },
  );
}

void addApiKeyToGitignore() {
  final io.File file = io.File('.gitignore');
  if (!file.existsSync()) {
    print(
      "[X] add api_key to .gitignore: .gitignore don't exist (run this command again when .gitignore already be created)",
    );
    return;
  }
  List<String> ignoreList = file.readAsLinesSync();
  if (!ignoreList.contains('.daily_docs/api_key.yaml')) {
    String newString = "";
    ignoreList.forEach((item) => newString += "$item\n");
    newString += ".daily_docs/api_key.yaml";
    file.writeAsStringSync(newString);
    print("[✓] add api_key to .gitignore: api_key added to .gitignore");
    return;
  }
  print(
    "[X] add api_key to .gitignore: api_key is already added to .gitignore",
  );
}

bool createTheConfigFile() {
  return createConfigFiles(
    filePath: './.daily_docs',
    fileName: 'config',
    fileExtension: 'yaml',
    additionalConfig: (file) {
      file.writeAsStringSync(createConfigString());
    },
  );
}

bool createConfigFiles({
  required String filePath,
  required String fileName,
  required String fileExtension,
  void Function(io.File)? additionalConfig,
}) {
  try {
    final io.File file = io.File("$filePath/$fileName.$fileExtension");
    file.createSync(exclusive: true, recursive: true);
    if (additionalConfig != null) {
      additionalConfig(file);
    }
    print("[✓] $fileName.$fileExtension: created");
    return true;
  } on io.FileSystemException {
    print("[X] $fileName.$fileExtension: already exist");
    return false;
  } on Exception catch (e) {
    print("Erro: $e");
    print("Ocorreu um erro inesperado!");
    return false;
  }
}

String createConfigString() {
  String finalString = "";
  String yamlTab = "  ";

  finalString += "#Add here you AI model\n";
  finalString += "ai_model: <your-ai-model>>\n";

  finalString += "#Choose between 'true' or 'false', if you want, or not, to save old readmes\n";
  finalString += "save_old_readme: false\n";

  finalString += "#Choose between 'commercial' or 'documentary' to decide the tone of the document\n";
  finalString += "readme_tone: documentary\n";

  finalString += "#Choose which contents you desire in your readme file using 'true' or 'false'\n";
  finalString += "#For more information about any content access: https://github.com/RichardLitt/standard-readme/blob/main/spec.md\n";
  finalString += "readme_optional_contents:\n";
  finalString += "${yamlTab}banner: false\n";
  finalString += "${yamlTab}badges: false\n";
  finalString += "${yamlTab}long_description: false\n";
  finalString += "${yamlTab}security: false\n";
  finalString += "${yamlTab}background: false\n";
  finalString += "${yamlTab}install: false\n";
  finalString += "${yamlTab}usage: false\n";
  finalString += "${yamlTab}extra_sections: false\n";
  finalString += "${yamlTab}api: false\n";
  finalString += "${yamlTab}maintainer(s): false\n";
  finalString += "${yamlTab}thanks: false\n";

  return finalString;
}

void showUsage() {
  print(
    "Usage: dart run daily_docs <flag> <optional-flag>\nIf necessary, use -h or --help for full usage text",
  );
}

void showHelpText() {
  print(
    "Usage: dart run daily_docs <flag> <optional-flag>\nFlags list:\nWithout flags: Open the interative menu\n-h or --help: Show this usage instruction\n-i or --init: Create the necessary files to daily_docs work in the current directory",
  );
}

String getTextFromFile({required String filePath}) {
  String fileText;
  try {
    fileText = io.File(filePath).readAsStringSync();
  } on Exception catch (e) {
    print(e);
    print("Houve um erro ao ler o arquivo $filePath");
    io.exit(1);
  }
  return fileText;
}

void menu() {}

void generate({
  required String actualReadmeText,
  required String aiModel,
  required String apiKey,
  required String basePrompt,
  required String devlog,
  required String readmeTemplate,
  required String saveOldReadmeText,
}) async {
  final String newReadme = await generateReadme(
    actualReadmeText: actualReadmeText,
    aiModel: aiModel,
    apiKey: apiKey,
    basePrompt: basePrompt,
    devlog: devlog,
    readmeTemplate: readmeTemplate,
  );

  print("");

  // saveOldReadmeOrNull
  saveTheOldReadmeOrNull(
    oldReadmeText: actualReadmeText,
    saveOldReadmeText: saveOldReadmeText,
  );

  // saveNewReadme
  getFileController(filePath: "README.md").writeAsStringSync(newReadme);

  print("Novo readme está pronto");
}

Future<String> generateReadme({
  required String devlog,
  required String apiKey,
  required String aiModel,
  required String basePrompt,
  required String actualReadmeText,
  required String readmeTemplate,
}) async {
  final client = http.Client();
  bool hasAccepted = false;
  Map<String, dynamic>? responseJson;

  String? userFeedback;
  String? generatedReadme;

  String generationStatus;
  int totalTokensUsage = 0;
  int totalInputTokensUsage = 0;
  int totalOutputTokensUsage = 0;

  while (!hasAccepted) {
    responseJson = await promptToAiANewReadme(
      devlog: devlog,
      apiKey: apiKey,
      aiModel: aiModel,
      basePrompt: basePrompt,
      actualReadmeText: actualReadmeText,
      readmeTemplate: readmeTemplate,
      userFeedback: userFeedback,
      generatedReadme: generatedReadme,
      client: client,
    );

    catchGeminiError(response: responseJson);

    generatedReadme = responseJson['steps'][1]['content'][0]['text'];

    generationStatus = responseJson['status'];
    totalTokensUsage += responseJson['usage']['total_tokens'] as int;
    totalInputTokensUsage += responseJson['usage']['total_input_tokens'] as int;
    totalOutputTokensUsage +=
        responseJson['usage']['total_output_tokens'] as int;

    print(generatedReadme);

    // askForAuthorizationToWriteNewReadme
    hasAccepted = askForAuthorizationToWriteNewReadme();

    if (!hasAccepted) {
      // askIfWantToCancelOrGiveAFeedback
      userFeedback = askIfWantToCancelOrGiveAFeedback();
    } else {
      showGenerationDetails(
        generationStatus: generationStatus,
        totalTokensUsage: totalTokensUsage,
        totalInputTokensUsage: totalInputTokensUsage,
        totalOutputTokensUsage: totalOutputTokensUsage,
      );
    }
  }

  return generatedReadme!;
}

Future<Map<String, dynamic>> promptToAiANewReadme({
  required String devlog,
  required String apiKey,
  required String aiModel,
  required String basePrompt,
  required String actualReadmeText,
  required String readmeTemplate,
  required String? userFeedback,
  required String? generatedReadme,
  required http.Client client,
}) async {
  http.Response response;
  Map<String, dynamic> responseJson;
  try {
    response = await client.post(
      Uri.https('generativelanguage.googleapis.com', 'v1beta/interactions'),
      headers: {
        "x-goog-api-key": apiKey,
        "Content-Type": "application/json",
        "Api-Revision": "2026-05-20",
      },
      body: jsonEncode({
        "model": aiModel,
        "input":
            "prompt:$basePrompt\n\ndevlog:$devlog\n\nactual_readme:$actualReadmeText\n\ngenerated_readme:$generatedReadme\n\nuser_feedback:$userFeedback\n\nreadme_template:$readmeTemplate",
      }),
    );
    responseJson = jsonDecode(response.body) as Map<String, dynamic>;
  } on http.ClientException catch (e) {
    print("Erro: $e");
    print("Houve um erro na requisição http");
    io.exit(2);
  } on Exception catch (e) {
    print("Erro: $e");
    io.exit(1);
  }

  // showGenerationDetails(generationStatus: responseJson['status'],total_tokens_usage: responseJson['usage']['total_tokens'], total_input_tokens_usage: responseJson['usage']['total_input_tokens'], total_output_tokens_usage: responseJson['usage']['total_output_tokens']);

  return responseJson;
}

void catchGeminiError({required Map<String, dynamic> response}) {
  if (response['error'] != null) {
    print("Ocorreu um erro no gemini.");
    print("Código: ${response["error"]["code"]}");
    print("Mensagem: ${response["error"]["message"]}");
    io.exit(3);
  }
}

bool askForAuthorizationToWriteNewReadme() {
  String? ttyResponse;
  while (ttyResponse == null) {
    print("");
    print("Gostaria de usar esse Readme? [S/N]\n");
    ttyResponse = io.stdin.readLineSync();
    switch (ttyResponse) {
      case "s" || "S":
        return true;
      case "n" || "N":
        return false;
      default:
        print("Input inválido.");
        ttyResponse = null;
    }
  }
  return false;
}

String? askIfWantToCancelOrGiveAFeedback() {
  String? ttyResponse;
  while (ttyResponse == null) {
    print("");
    print(
      "Quer dar um feedback para ia gerar novamente ou só cancelar a operação? \n[F] Dar feedback\n[C] Cancelar\n",
    );
    ttyResponse = io.stdin.readLineSync();
    switch (ttyResponse) {
      case "f" || "F":
        print("Escreva o que gostaria de passar para a ia:\n");
        ttyResponse = io.stdin.readLineSync();
        break;
      case "c" || "C":
        print("Cancelando geração do readme");
        io.exit(0);
      default:
        print("Input inválido.");
        ttyResponse = null;
    }
  }
  return ttyResponse;
}

void showGenerationDetails({
  required String generationStatus,
  required int totalTokensUsage,
  required int totalInputTokensUsage,
  required int totalOutputTokensUsage,
}) {
  print("");
  print("Generation Details:");
  print("Status:$generationStatus");
  print(
    "Token usage / Total: $totalTokensUsage / Input: $totalInputTokensUsage / Output: $totalOutputTokensUsage",
  );
  print("");
}

void saveTheOldReadmeOrNull({
  required String oldReadmeText,
  required String saveOldReadmeText,
}) {
  bool saveOldReadme = false;
  String? ttyResponse;
  try {
    saveOldReadme = bool.parse(saveOldReadmeText);
  } on FormatException catch (e) {
    print("O arquivo SAVE_OLD_README está mal configurado ou não existe");
    print("Erro: $e");
    while (ttyResponse == null) {
      print("");
      print(
        "Cancelar operação ou seguir sem salvar o README atual?\n[C] Cancelar\n[S] Seguir sem salvar",
      );
      ttyResponse = io.stdin.readLineSync();
      switch (ttyResponse) {
        case "c" || "C":
          io.exit(0);
        case "s" || "S":
          return;
        default:
          print("Input inválido.");
          ttyResponse = null;
      }
    }
  }
  if (saveOldReadme) {
    final DateTime timeNow = DateTime.now();
    createOldReadmeFile(time: timeNow);
    final io.File file = getFileController(
      filePath:
          'old_readme/${timeNow.year}${timeNow.month}${timeNow.day}T${timeNow.hour}${timeNow.minute}${timeNow.second}_readme.md',
    );
    file.writeAsStringSync(oldReadmeText);
  }
}

void createOldReadmeFile({required DateTime time}) {
  io.File(
    'old_readme/${time.year}${time.month}${time.day}T${time.hour}${time.minute}${time.second}_readme.md',
  ).createSync(recursive: true);
}

io.File getFileController({required String filePath}) {
  return io.File(filePath);
}
