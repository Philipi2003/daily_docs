import 'dart:io' as io;

import 'package:http/http.dart' as http;

import 'dart:convert';

void main() async {
  final String devlog = getTextFromFile(filePath: "devlog.md");
  final String actualReadmeText = getTextFromFile(filePath: "README.md");
  final String basePrompt = getTextFromFile(filePath: "prompt.md");
  final String readmeTemplate = getTextFromFile(filePath: "readme.template.md");
  final String apiKey = getTextFromFile(filePath: "API_KEY.md");
  final String aiModel = getTextFromFile(filePath: "AI_MODEL.md");
  final String saveOldReadmeText = getTextFromFile(
    filePath: 'SAVE_OLD_README.md',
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
