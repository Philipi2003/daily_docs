import 'dart:io' as io;
import 'package:http/http.dart' as http;
import 'dart:convert';
void main() async {
  int total_tokens_usage = 0;
  int total_input_tokens_usage = 0;
  int total_output_tokens_usage = 0;
  bool has_accepted = false;
  String? generationStatus;
  String? userFeedback;
  String? generateReadme;
  String? ttyResponse;

  // getDevlogText
  final String devlog = io.File('devlog.md').readAsStringSync();
  // getActualReadmeFile
  final io.File actualReadme = io.File('README.md');
  // getActualReadmeText
  final String actualReadmeText = actualReadme.readAsStringSync();
  // getPrompt
  final String prompt = io.File('prompt.md').readAsStringSync();
  // getReadmeTemplate
  final String readmeTemplate = io.File('readme.template.md').readAsStringSync();

  // getApikey
  final String apiKey = io.File("API_KEY.md").readAsStringSync();
  // getAiModel
  final String aiModel = io.File("AI_MODEL.md").readAsStringSync();

  final client = http.Client();
  Map<String,dynamic>? responseJson;

  // generateReadme
  while(!has_accepted){
    try{
      http.Response response = await client.post(
        Uri.https('generativelanguage.googleapis.com', 'v1beta/interactions'),
        headers: {
          "x-goog-api-key":apiKey,
          "Content-Type":"application/json",
          "Api-Revision":"2026-05-20"
        },
        body:jsonEncode({
          "model":aiModel,
          "input": "prompt:$prompt\n\ndevlog:$devlog\n\nactual_readme:$actualReadmeText\n\ngenerated_readme:$generateReadme\n\nuser_feedback:$userFeedback\n\nreadme_template:$readmeTemplate"
        }));
      responseJson = jsonDecode(response.body) as Map<String,dynamic>;
    } on http.ClientException catch(e){
      print("Houve um erro na requisição http");
      print("Erro: $e");
      io.exit(2);
    } on Exception catch(e){
      print("Erro: $e");
      io.exit(1);
    }

    // catchGeminiError
    if(responseJson['error'] != null){
      print("Ocorreu um erro no gemini.");
      print("Código: ${responseJson["error"]["code"]}");
      print("Mensagem: ${responseJson["error"]["message"]}");
      io.exit(3);
    }

    // saveGeneratedReadme
    generateReadme = responseJson['steps'][1]['content'][0]['text'];

    // saveGenerationStatus
    generationStatus = responseJson['status'];

    // saveGenerationTokenUsage
    total_tokens_usage += responseJson['usage']['total_tokens'] as int;
    total_input_tokens_usage += responseJson['usage']['total_input_tokens'] as int;
    total_output_tokens_usage += responseJson['usage']['total_output_tokens'] as int;

    // showGeneratedReadme
    print(generateReadme);

    // askForAuthorizationToWriteNewReadme
    while(ttyResponse == null){
      print("");
      print("Gostaria de usar esse Readme? [S/N]\n");
      ttyResponse = io.stdin.readLineSync();
      switch(ttyResponse){
        case "s" || "S":
          has_accepted = true;
          break;
        case "n" || "N":
          break;
        default:
          print("Input inválido.");
          ttyResponse = null;
      }
    }
    ttyResponse = null;

    if(!has_accepted){
      // askIfWantToCancelOrGiveAFeedback
      while(ttyResponse == null){
        print("");
        print("Quer dar um feedback para ia gerar novamente ou só cancelar a operação? \n[F] Dar feedback\n[C] Cancelar\n");
        ttyResponse = io.stdin.readLineSync();
        switch(ttyResponse){
          case "f" || "F":
            print("Escreva o que gostaria de passar para a ia:\n");
            userFeedback = io.stdin.readLineSync();
            break;
          case "c" || "C":
            print("Cancelando geração do readme");
            io.exit(0);
          default:
            print("Input inválido.");
            ttyResponse = null;
        }
      }
      ttyResponse = null;
    }

  }

  print("");

  // showGenerationDetails
  print("Status:$generationStatus");
  print("Token usage / Total: $total_tokens_usage / Input: $total_input_tokens_usage / Output: $total_output_tokens_usage");

  // saveOldReadmeOrNull
  bool saveOldReadme = false;
  try{
    saveOldReadme = bool.parse(io.File('SAVE_OLD_README.md').readAsStringSync());
  } on FormatException catch(e){
    print("O arquivo SAVE_OLD_README está mal configurado ou não existe");
    print("Erro: $e");
    while(ttyResponse == null){
        print("");
        print("Cancelar operação ou seguir sem salvar o README atual?\n[C] Cancelar\n[S] Seguir sem salvar");
        ttyResponse = io.stdin.readLineSync();
        switch(ttyResponse){
          case "c" || "C":
            io.exit(0);
          case "s" || "S":
            break;
          default:
            print("Input inválido.");
            ttyResponse = null;
        }
      }
      ttyResponse = null;
  }
  if(saveOldReadme){
    final DateTime timeNow = DateTime.now();
    io.File('old_readme/${timeNow.year}${timeNow.month}${timeNow.day}T${timeNow.hour}${timeNow.minute}${timeNow.second}_readme.md').createSync(recursive: true);
    final io.File file = io.File('old_readme/${timeNow.year}${timeNow.month}${timeNow.day}T${timeNow.hour}${timeNow.minute}${timeNow.second}_readme.md');
    file.writeAsStringSync(actualReadmeText);
  }

  // saveNewReadme
  actualReadme.writeAsStringSync(generateReadme!);

  print("Novo readme está pronto");
}
