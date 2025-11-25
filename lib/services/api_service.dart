import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // 브라우저에서 실행되므로 호스트의 localhost로 접근
  static const String baseUrl = 'http://localhost:8400';

  /// 사용자 메시지를 백엔드로 전송하고 LLM 응답을 받아옵니다
  static Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? '응답을 받을 수 없습니다.';
      } else {
        throw Exception('서버 오류: ${response.statusCode} //');
      }
    } catch (e) {
      throw Exception('요청 실패: $e');
    }
  }
}

