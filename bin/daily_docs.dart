import 'dart:io' as io;
import 'package:http/http.dart' as http;
import 'dart:convert';
void main() async {
  final String devlog = io.File('devlog.md').readAsStringSync();
  final io.File actualReadme = io.File('README.md');
  final String actualReadmeText = actualReadme.readAsStringSync();
  final String prompt = io.File('prompt.md').readAsStringSync();
  final String readmeTemplate = io.File('readme.template.md').readAsStringSync();

  final String apiKey = io.File("API_KEY.md").readAsStringSync();
  final String aiModel = io.File("AI_MODEL.md").readAsStringSync();

  final client = http.Client();
  final response = await client.post(
      Uri.https('generativelanguage.googleapis.com', 'v1beta/interactions'),
      headers: {
        "x-goog-api-key":apiKey,
        "Content-Type":"application/json",
        "Api-Revision":"2026-05-20"
      },
      body:jsonEncode({
        "model":aiModel,
        "input": "prompt:$prompt\n\ndevlog:$devlog\n\nactual_readme:$actualReadmeText\n\nreadme_template:$readmeTemplate"
      }));
  final responseJson = jsonDecode(response.body) as Map;
  
  print("");
  print("Status:${responseJson['status']}");
  print("Token usage / Total: ${responseJson['usage']['total_tokens']} / Input: ${responseJson['usage']['total_input_tokens']} / Output: ${responseJson['usage']['total_output_tokens']}");

  final String newReadme = responseJson['steps'][1]['content'][0]['text'];
  actualReadme.writeAsStringSync(newReadme);

  print("Novo readme está pronto");
}
