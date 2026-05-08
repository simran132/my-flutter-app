import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String apiKey = "AIzaSyDb7u0yYdPHZzdMO8FD-oHGSV8lsRhk3ew";

  static Future<Map<String, dynamic>> chat(String prompt) async {
    final res = await http.post(
      Uri.parse(
        "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent?key=$apiKey"
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ]
      }),
    );

    final data = jsonDecode(res.body);
    String text = data['candidates'][0]['content']['parts'][0]['text'];

    // Extract JSON safely
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    try {
      return jsonDecode(text.substring(start, end + 1));
    } catch (_) {
      return {"reply": text, "items_to_add": []};
    }
  }
}