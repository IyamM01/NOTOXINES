import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatbotService {
  final String baseUrl = "https://n8n.pesenajadulu.my.id/webhook/chatbot";

  /// Kirim pesan ke chatbot n8n dan terima respons teks
  Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"message": message}),
      );

      if (response.statusCode == 200) {
        // Parsing sesuai format JSON dari n8n
        final data = jsonDecode(response.body);

        // Jika n8n mengirim object { "reply": "..." }
        if (data is Map && data.containsKey("reply")) {
          return data["reply"];
        }

        // Jika respons langsung berupa teks
        if (response.body.isNotEmpty &&
            response.body.startsWith("{") == false) {
          return response.body;
        }

        return jsonEncode(data);
      } else {
        return "Gagal terhubung ke server (${response.statusCode})";
      }
    } catch (e) {
      return "Terjadi kesalahan: $e";
    }
  }
}
