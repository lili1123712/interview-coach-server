/// 岗位
class Job {
  final String id;
  final String name;
  final String nameEn;
  final String icon;
  final String category;

  const Job({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.icon,
    required this.category,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['name_en'] as String,
      icon: json['icon'] as String,
      category: json['category'] as String,
    );
  }
}

/// 面试类型
class InterviewType {
  final String id;
  final String name;
  final String nameEn;
  final String lang;
  final String desc;

  const InterviewType({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.lang,
    required this.desc,
  });

  factory InterviewType.fromJson(Map<String, dynamic> json) {
    return InterviewType(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['name_en'] as String,
      lang: json['lang'] as String,
      desc: json['desc'] as String,
    );
  }
}

/// 难度等级
class Difficulty {
  final String id;
  final String name;
  final String nameEn;
  final int level;

  const Difficulty({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.level,
  });

  factory Difficulty.fromJson(Map<String, dynamic> json) {
    return Difficulty(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['name_en'] as String,
      level: json['level'] as int,
    );
  }
}

/// 消息
class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final double? score;
  final String? scoreFeedback;
  final String? suggestion;

  const ChatMessage({
    required this.role,
    required this.content,
    this.score,
    this.scoreFeedback,
    this.suggestion,
  });

  factory ChatMessage.ai(String rawContent) {
    String content = rawContent;
    double? score;
    String? scoreFeedback;
    String? suggestion;

    // 提取 [评分: X/10 - ...] 或 [Rating: X/10 - ...]
    final scoreRegExp = RegExp(
      r'\[(?:评分|Rating):\s*(\d+(?:\.\d+)?)/10\s*-?\s*(.*?)\]',
    );
    final scoreMatch = scoreRegExp.firstMatch(rawContent);
    if (scoreMatch != null) {
      score = double.tryParse(scoreMatch.group(1)!);
      scoreFeedback = scoreMatch.group(2)?.trim();
      content = content.replaceFirst(scoreMatch.group(0)!, '').trim();
    }

    // 提取 (Suggestion: ...) 或 (建议: ...)
    final sugRegExp = RegExp(
      r'\((?:Suggestion|建议)[：:]?\s*(.*?)\)',
      caseSensitive: false,
    );
    final sugMatch = sugRegExp.firstMatch(content);
    if (sugMatch != null) {
      suggestion = sugMatch.group(1)?.trim();
      content = content.replaceFirst(sugMatch.group(0)!, '').trim();
    }

    return ChatMessage(
      role: 'assistant',
      content: content,
      score: score,
      scoreFeedback: scoreFeedback,
      suggestion: suggestion,
    );
  }

  factory ChatMessage.user(String text) {
    return ChatMessage(role: 'user', content: text);
  }

  Map<String, String> toJson() => {'role': role, 'content': content};
}

/// 面试评分结果
class InterviewResult {
  final double overallScore;
  final double professionalism;
  final double communication;
  final double experience;
  final double logic;
  final String feedback;
  final List<String> strengths;
  final List<String> improvements;

  const InterviewResult({
    required this.overallScore,
    required this.professionalism,
    required this.communication,
    required this.experience,
    required this.logic,
    required this.feedback,
    required this.strengths,
    required this.improvements,
  });

  factory InterviewResult.fromJson(Map<String, dynamic> json) {
    return InterviewResult(
      overallScore: _num(json['overall_score']),
      professionalism: _num(json['professionalism']),
      communication: _num(json['communication']),
      experience: _num(json['experience']),
      logic: _num(json['logic']),
      feedback: json['feedback'] as String? ?? '',
      strengths: (json['strengths'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      improvements: (json['improvements'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  static double _num(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return 0.0;
  }
}
