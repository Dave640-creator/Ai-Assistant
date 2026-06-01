import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent';
  static const String _systemPrompt = '''
You are an expert AI coding assistant. Your job is to:
- Help with code problems, bugs, and errors
- Explain code clearly and concisely
- Suggest best practices and improvements
- Write clean, efficient code in any programming language
- Always format code in proper markdown code blocks with language specified
- Be direct and practical — give working solutions

When showing code, always use markdown code blocks like:
```python
# your code here
```

Keep explanations short and focused. Prioritize working code over long explanations.
''';

  Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('gemini_api_key') ?? '';
  }

  Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', key);
  }

  Future<String> sendMessage(
      List<Map<String, dynamic>> conversationHistory) async {
    final apiKey = await getApiKey();

    if (apiKey.isEmpty) {
      throw Exception(
          'API key not set. Please add your Gemini API key in Settings.');
    }

    // Build contents from conversation history
    final contents = <Map<String, dynamic>>[];

    // Add system instruction as first user message if history is just starting
    for (final msg in conversationHistory) {
      contents.add({
        'role': msg['isUser'] ? 'user' : 'model',
        'parts': [
          {'text': msg['content']}
        ]
      });
    }

    final requestBody = {
      'system_instruction': {
        'parts': [
          {'text': _systemPrompt}
        ]
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.7,
        'topK': 40,
        'topP': 0.95,
        'maxOutputTokens': 8192,
      },
      'safetySettings': [
        {
          'category': 'HARM_CATEGORY_HARASSMENT',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
        {
          'category': 'HARM_CATEGORY_HATE_SPEECH',
          'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
        },
      ]
    };

    final response = await http.post(
      Uri.parse('$_baseUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text =
          data['candidates'][0]['content']['parts'][0]['text'] as String;
      return text;
    } else if (response.statusCode == 400) {
      throw Exception(
          'Invalid API key. Please check your Gemini API key in Settings.');
    } else if (response.statusCode == 429) {
      throw Exception(
          'Rate limit reached. Please wait a moment and try again.');
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error']['message'] ?? 'Unknown error occurred');
    }
  }
}
