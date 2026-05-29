import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../interview_provider.dart';

/// 面试评分结果页面
class EvaluateResultScreen extends StatelessWidget {
  const EvaluateResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InterviewProvider>(
      builder: (context, provider, _) {
        final result = provider.latestResult;

        if (result == null) {
          return _buildEmpty();
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              '面试报告',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: '重新面试',
                onPressed: () => provider.reset(),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // 总分
                _buildOverallScore(result.overallScore),
                const SizedBox(height: 20),

                // 五个维度
                _buildScoreGrid(result),
                const SizedBox(height: 24),

                // 评价
                _buildFeedback(result.feedback),
                const SizedBox(height: 16),

                // 优点
                _buildListCard(
                  '✅ 优点',
                  const Color(0xFF22C55E),
                  result.strengths,
                ),
                const SizedBox(height: 16),

                // 改进建议
                _buildListCard(
                  '💡 改进建议',
                  const Color(0xFFF59E0B),
                  result.improvements,
                ),
                const SizedBox(height: 16),

                // 重新面试按钮
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => provider.reset(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('重新开始面试'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF8B5CF6),
                      side: const BorderSide(color: Color(0xFF8B5CF6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('面试报告', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📊', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 20),
            const Text(
              '还没有面试报告',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '完成一场面试后，AI 会生成详细的评估报告',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallScore(double score) {
    // 根据分数显示不同颜色
    final color = score >= 80
        ? const Color(0xFF22C55E)
        : score >= 60
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444);

    final grade = score >= 90
        ? '优秀'
        : score >= 80
            ? '良好'
            : score >= 70
                ? '中等'
                : score >= 60
                    ? '及格'
                    : '需加强';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            score.toStringAsFixed(0),
            style: TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '综合评分',
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              grade,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreGrid(dynamic result) {
    final items = [
      ('专业能力', result.professionalism, const Color(0xFF8B5CF6), Icons.code),
      ('沟通表达', result.communication, const Color(0xFF3B82F6), Icons.chat),
      ('项目经验', result.experience, const Color(0xFF22D3EE), Icons.work),
      ('逻辑思维', result.logic, const Color(0xFF22C55E), Icons.psychology),
    ];

    return Column(
      children: [
        Row(
          children: [
            _buildScoreCard(items[0].$1, items[0].$2, items[0].$3, items[0].$4),
            const SizedBox(width: 12),
            _buildScoreCard(items[1].$1, items[1].$2, items[1].$3, items[1].$4),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildScoreCard(items[2].$1, items[2].$2, items[2].$3, items[2].$4),
            const SizedBox(width: 12),
            _buildScoreCard(items[3].$1, items[3].$2, items[3].$3, items[3].$4),
          ],
        ),
      ],
    );
  }

  Widget _buildScoreCard(
      String label, double score, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              score.toStringAsFixed(0),
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: score / 100.0,
                backgroundColor: const Color(0xFF334155),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedback(String feedback) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.rate_review_outlined,
                  size: 18, color: Color(0xFF8B5CF6)),
              SizedBox(width: 8),
              Text(
                '综合评价',
                style: TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            feedback,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListCard(
      String title, Color accentColor, List<String> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFF1F5F9),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 6,
                      color: accentColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          if (items.isEmpty)
            const Text(
              '暂无数据',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
        ],
      ),
    );
  }
}
