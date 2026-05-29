import 'dart:convert';
import 'package:http/http.dart' as http;

/// Interview Coach API 服务
class ApiService {
  static const String _prodUrl = 'https://interview-coach-production-299c.up.railway.app';
  static const String _localUrl = 'http://10.0.2.2:8001';
  static String _baseUrl = _prodUrl;

  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  static void setBaseUrl(String url) {
    _baseUrl = url;
  }

  static String get baseUrl => _baseUrl;

  Future<bool> healthCheck() async {
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// 自动检测可用服务器
  Future<String> detectServer() async {
    try {
      final res = await http
          .get(Uri.parse('$_localUrl/health'))
          .timeout(const Duration(seconds: 2));
      if (res.statusCode == 200) {
        _baseUrl = _localUrl;
        return _localUrl;
      }
    } catch (_) {}

    try {
      final res = await http
          .get(Uri.parse('$_prodUrl/health'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        _baseUrl = _prodUrl;
        return _prodUrl;
      }
    } catch (_) {}

    return '';
  }

  /// 获取岗位列表
  Future<List<Map<String, dynamic>>> getJobs() async {
    final res = await http.get(Uri.parse('$_baseUrl/jobs'));
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(res.body));
    }
    throw Exception('Failed to load jobs: ${res.statusCode}');
  }

  /// 获取面试类型
  Future<List<Map<String, dynamic>>> getInterviewTypes() async {
    final res = await http.get(Uri.parse('$_baseUrl/interview-types'));
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(res.body));
    }
    throw Exception('Failed to load interview types: ${res.statusCode}');
  }

  /// 获取难度等级
  Future<List<Map<String, dynamic>>> getDifficulties() async {
    final res = await http.get(Uri.parse('$_baseUrl/difficulties'));
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(res.body));
    }
    throw Exception('Failed to load difficulties: ${res.statusCode}');
  }

  /// 面试对话
  Future<Map<String, dynamic>> chat({
    required List<Map<String, String>> messages,
    String job = 'java',
    String interviewType = 'cn_general',
    String difficulty = 'medium',
    String resume = '',
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'messages': messages,
        'job': job,
        'interview_type': interviewType,
        'difficulty': difficulty,
        'resume': resume,
      }),
    );
    if (res.statusCode == 200) {
      return json.decode(res.body);
    }
    throw Exception('Chat API error: ${res.statusCode} ${res.body}');
  }

  /// 整场面试评估
  Future<Map<String, dynamic>> evaluate({
    required List<Map<String, String>> messages,
    String job = 'java',
    String interviewType = 'cn_general',
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/evaluate'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'messages': messages,
        'job': job,
        'interview_type': interviewType,
      }),
    );
    if (res.statusCode == 200) {
      return json.decode(res.body);
    }
    throw Exception('Evaluate API error: ${res.statusCode} ${res.body}');
  }

  /// 单个回答评估
  Future<Map<String, dynamic>> evaluateAnswer({
    required String question,
    required String answer,
    String job = 'java',
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/evaluate-answer'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'question': question,
        'answer': answer,
        'job': job,
      }),
    );
    if (res.statusCode == 200) {
      return json.decode(res.body);
    }
    throw Exception('Evaluate answer error: ${res.statusCode} ${res.body}');
  }
}
