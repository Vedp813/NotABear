import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  final String llmUrl;
  final String screenerUrl;
  final String token;

  ChatService({
    required this.llmUrl,
    required this.screenerUrl,
    required this.token,
  });

  /// Call LLM API with streaming support
  /// The callback [onStreamUpdate] will be called with partial messages.
  /// `isNewMessage` = true indicates a new LLM response block.
  Future<Map<String, dynamic>> sendPromptStreamed(
    String prompt, {
    required Function(String partialMessage, bool isNewMessage) onStreamUpdate,
    String? threadId,
  }) async {
    print('ChatService: Authorization header => Bearer $token');

    final Map<String, dynamic> body = {'prompt': prompt};
    if (threadId != null && threadId.isNotEmpty) {
      body['thread_id'] = threadId;
    }
    final request = http.Request('POST', Uri.parse(llmUrl))
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
      ..body = jsonEncode(body);

    final client = http.Client();
    final streamedResponse = await client.send(request);

    if (streamedResponse.statusCode != 200) {
      final responseBody = await streamedResponse.stream.bytesToString();
      throw Exception(
        'ChatService: Failed with status ${streamedResponse.statusCode}, body: $responseBody',
      );
    }

    // Track state for new messages
    bool isNewMessage = true;
    StringBuffer currentMessageBuffer = StringBuffer();
    Map<String, dynamic>? finalResponse;

    await streamedResponse.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .forEach((line) {
          line = line.trim();
          if (line.isEmpty) return;

          if (!line.startsWith('data:')) {
            print('ChatService: Ignored line: $line');
            return;
          }

          final jsonPart = line.replaceFirst('data:', '').trim();
          try {
            final decoded = jsonDecode(jsonPart);

            if (decoded['action_type'] == 'llm_response') {
              // LLM message streaming
              final message = decoded['message'] ?? "";
              currentMessageBuffer.write(message);

              // Send updated partial message to UI
              onStreamUpdate(currentMessageBuffer.toString(), isNewMessage);

              // After first chunk, subsequent chunks are considered continuation of the same message
              isNewMessage = false;
            } else if (decoded['action_type'] == 'screen_stock') {
              // Stock screen event
              finalResponse = decoded;
            }
          } catch (e) {
            print('ChatService: Failed to parse line "$line" => $e');
          }
        });

    client.close();
    return finalResponse ?? {'action_type': 'llm_response'};
  }

  /// Call Screener API with query
  Future<List<dynamic>> fetchScreenResults(String query) async {
    print('ChatService: Fetching stock results for query "$query"');
    print('ChatService: Authorization header => Bearer $token');

    final response = await http.post(
      Uri.parse(screenerUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({"query": query}),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      print('ChatService: Stock results = $json');
      return json['results'] ?? [];
    } else {
      throw Exception(
        'ChatService: Failed to fetch stock results [${response.statusCode}]',
      );
    }
  }
}
