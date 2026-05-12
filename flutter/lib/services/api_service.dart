import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ⚠️ Đổi IP nếu dùng thiết bị thật (thay localhost bằng IP máy tính)
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  // ── Lưu & lấy JWT token ─────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Auth ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body);
    if (res.statusCode == 200 && body['token'] != null) {
      await saveToken(body['token']);
    }
    return body;
  }

  // ── Todo CRUD ────────────────────────────────────────────────────────
  static Future<List<dynamic>> getTodos() async {
    final res = await http.get(
      Uri.parse('$baseUrl/todo'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  static Future<Map<String, dynamic>?> createTodo(
      String title, String description) async {
    final res = await http.post(
      Uri.parse('$baseUrl/todo'),
      headers: await _authHeaders(),
      body: jsonEncode({'title': title, 'description': description}),
    );
    if (res.statusCode == 201) return jsonDecode(res.body);
    return null;
  }

  static Future<Map<String, dynamic>?> updateTodo(
      String id, String title, String description) async {
    final res = await http.put(
      Uri.parse('$baseUrl/todo/$id'),
      headers: await _authHeaders(),
      body: jsonEncode({'title': title, 'description': description}),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }

  static Future<bool> deleteTodo(String id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/todo/$id'),
      headers: await _authHeaders(),
    );
    return res.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> toggleComplete(String id) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/todo/$id/complete'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }
}
