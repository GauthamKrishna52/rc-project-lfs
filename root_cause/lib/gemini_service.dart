import 'dart:convert';
import 'package:http/http.dart' as http;

// A class to structure the response from the Gemini API.
class GeminiResponse {
  final String text;
  GeminiResponse(this.text);
}

// This class will manage all interactions with the Google Gemini API.
class GeminiService {
  // --- IMPORTANT ---
  // Make sure this is your actual Gemini API key.
  final String _apiKey = "YOUR_API_KEY";
  
  // Switched to a newer, more available model and the corresponding API version.
  final String _model = 'gemini-1.5-flash-latest';

  // This function sends a text query to the Gemini AI and gets a response.
  Future<GeminiResponse> generateText(String prompt) async {
    final apiUrl =
        'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey';

    // The system instructions are formatted as the first part of the conversation.
    final contents = [
      {
        "role": "user",
        "parts": [{
          "text": "You are an expert agricultural assistant named 'Root Cause'. Your audience is farmers in India with low technical literacy. Provide simple, clear, and actionable advice in short paragraphs. Avoid jargon. Respond in the language of the user's query. Keep your answers concise and easy to understand."
        }]
      },
      {
        "role": "model",
        "parts": [{
          "text": "Okay, I am ready to help."
        }]
      },
      {
        "role": "user",
        "parts": [{"text": prompt}]
      }
    ];

    final payload = {
      "contents": contents,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? "No content found in response.";
        return GeminiResponse(text);
      } else {
        final error = jsonDecode(response.body);
        return GeminiResponse("Error from AI: ${error['error']['message']}");
      }
    } catch (e) {
      // Handle network or other unexpected errors.
      return GeminiResponse("An error occurred. Please check your internet connection.");
    }
  }
}

