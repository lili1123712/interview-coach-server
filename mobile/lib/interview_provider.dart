import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'api_service.dart';
import 'models.dart';

/// 面试状态管理
class InterviewProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  // ─── 配置数据 ───
  List<Job> _jobs = [];
  List<InterviewType> _interviewTypes = [];
  List<Difficulty> _difficulties = [];

  Job? _selectedJob;
  InterviewType? _selectedType;
  Difficulty? _selectedDifficulty;
  String _resume = '';

  // ─── 对话状态 ───
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isInterviewStarted = false;
  String? _error;

  // ─── 语音 ───
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isListening = false;
  bool _autoSpeak = true;

  // ─── 评分 ───
  InterviewResult? _latestResult;

  // Getters
  List<Job> get jobs => _jobs;
  List<InterviewType> get interviewTypes => _interviewTypes;
  List<Difficulty> get difficulties => _difficulties;
  Job? get selectedJob => _selectedJob;
  InterviewType? get selectedType => _selectedType;
  Difficulty? get selectedDifficulty => _selectedDifficulty;
  String get resume => _resume;
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isInterviewStarted => _isInterviewStarted;
  String? get error => _error;
  bool get isListening => _isListening;
  bool get autoSpeak => _autoSpeak;
  InterviewResult? get latestResult => _latestResult;

  InterviewProvider() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
    } catch (_) {}
  }

  // ─── 初始化加载 ───

  Future<void> loadConfig() async {
    try {
      final results = await Future.wait([
        _api.getJobs(),
        _api.getInterviewTypes(),
        _api.getDifficulties(),
      ]);
      _jobs = (results[0] as List).map((j) => Job.fromJson(j)).toList();
      _interviewTypes = (results[1] as List)
          .map((t) => InterviewType.fromJson(t))
          .toList();
      _difficulties = (results[2] as List)
          .map((d) => Difficulty.fromJson(d))
          .toList();

      // 设置默认值
      if (_selectedJob == null && _jobs.isNotEmpty) {
        _selectedJob = _jobs.first;
      }
      if (_selectedType == null && _interviewTypes.isNotEmpty) {
        _selectedType = _interviewTypes.first;
      }
      if (_selectedDifficulty == null && _difficulties.isNotEmpty) {
        _selectedDifficulty = _difficulties[1]; // 默认中等
      }
      notifyListeners();
    } catch (e) {
      _error = '加载配置失败: $e';
      notifyListeners();
    }
  }

  // ─── 选择器 ───

  void selectJob(Job job) {
    _selectedJob = job;
    notifyListeners();
  }

  void selectType(InterviewType type) {
    _selectedType = type;
    notifyListeners();
  }

  void selectDifficulty(Difficulty d) {
    _selectedDifficulty = d;
    notifyListeners();
  }

  void setResume(String text) {
    _resume = text;
    notifyListeners();
  }

  // ─── 开始面试 ───

  Future<void> startInterview() async {
    if (_selectedJob == null || _selectedType == null || _selectedDifficulty == null) {
      _error = '请先选择岗位、面试类型和难度';
      notifyListeners();
      return;
    }

    _messages = [];
    _isInterviewStarted = true;
    _isLoading = true;
    _latestResult = null;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.chat(
        messages: [],
        job: _selectedJob!.id,
        interviewType: _selectedType!.id,
        difficulty: _selectedDifficulty!.id,
        resume: _resume,
      );
      final reply = ChatMessage.ai(res['reply'] as String);
      _messages.add(reply);
      _isLoading = false;
      notifyListeners();

      if (_autoSpeak) {
        await _tts.speak(reply.content);
      }
    } catch (e) {
      _error = '无法开始面试: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── 发送回答 ───

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || _isLoading) return;

    _messages.add(ChatMessage.user(text.trim()));
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.chat(
        messages: _messages.map((m) => m.toJson()).toList(),
        job: _selectedJob!.id,
        interviewType: _selectedType!.id,
        difficulty: _selectedDifficulty!.id,
        resume: _resume,
      );
      final reply = ChatMessage.ai(res['reply'] as String);
      _messages.add(reply);
      _isLoading = false;
      notifyListeners();

      if (_autoSpeak && _selectedType!.lang == 'en') {
        await _tts.speak(reply.content);
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── 开始/停止语音输入 ───

  Future<void> startListening() async {
    final available = await _speech.initialize();
    if (!available) {
      _error = '语音识别不可用';
      notifyListeners();
      return;
    }
    _isListening = true;
    notifyListeners();

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          final text = result.recognizedWords;
          if (text.isNotEmpty) {
            sendMessage(text);
          }
          stopListening();
        }
      },
      localeId: _selectedType?.lang == 'en' ? 'en_US' : 'zh_CN',
      listenFor: const Duration(seconds: 60),
    );
  }

  void stopListening() {
    _speech.stop();
    _isListening = false;
    notifyListeners();
  }

  void toggleAutoSpeak() {
    _autoSpeak = !_autoSpeak;
    notifyListeners();
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  // ─── 评分 ───

  Future<InterviewResult?> evaluate() async {
    if (_messages.isEmpty) return null;
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _api.evaluate(
        messages: _messages.map((m) => m.toJson()).toList(),
        job: _selectedJob!.id,
        interviewType: _selectedType!.id,
      );
      _latestResult = InterviewResult.fromJson(res);
      _isLoading = false;
      notifyListeners();
      return _latestResult;
    } catch (e) {
      _error = '评分失败: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ─── 重置 ───

  void reset() {
    _messages = [];
    _isInterviewStarted = false;
    _isLoading = false;
    _error = null;
    _latestResult = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ─── 开场白 ───

  String get openingText {
    if (_selectedJob == null || _selectedType == null) return '';
    final lang = _selectedType!.lang;
    if (lang == 'en') {
      return '👋 Let\'s start the ${_selectedJob!.nameEn} interview!\n'
          'Type in your answers or use voice input.';
    }
    return '👋 准备好了吗？开始 ${_selectedJob!.name} 面试！\n'
        '输入你的回答，或用语音输入。';
  }

  @override
  void dispose() {
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }
}
