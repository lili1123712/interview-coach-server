import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../interview_provider.dart';
import '../models.dart';

/// 面试准备页面 — 选择岗位、面试类型、难度
class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InterviewProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'AI 面试助手',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 顶部品牌区
                _buildHeader(),
                const SizedBox(height: 24),

                // 岗位选择
                _buildSectionTitle('岗位', '选择你应聘的岗位'),
                const SizedBox(height: 12),
                _buildJobGrid(provider),
                const SizedBox(height: 24),

                // 面试类型
                _buildSectionTitle(
                    '面试类型',
                    '中文 / 英文 / 技术面 / HR面'
                ),
                const SizedBox(height: 12),
                _buildTypeGrid(provider),
                const SizedBox(height: 24),

                // 难度
                _buildSectionTitle('难度', '面试题目难度等级'),
                const SizedBox(height: 12),
                _buildDifficultyRow(provider),
                const SizedBox(height: 24),

                // 简历信息
                _buildSectionTitle('简历信息（可选）', '输入后 AI 会根据简历针对性提问'),
                const SizedBox(height: 12),
                _buildResumeInput(provider),
                const SizedBox(height: 32),

                // 开始按钮
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: () => _startInterview(context, provider),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      '开始面试',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFF22D3EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Text('🎯', style: TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'AI Interview Coach',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '模拟真实面试，AI 评分，针对性提升',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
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
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildJobGrid(InterviewProvider provider) {
    if (provider.jobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // 按分类分组
    final categories = <String, List<Job>>{};
    for (final job in provider.jobs) {
      categories.putIfAbsent(job.category, () => []).add(job);
    }

    return Column(
      children: categories.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: entry.value.map((job) {
                  final isSelected = provider.selectedJob?.id == job.id;
                  return _ChoiceChip(
                    label: '${job.icon} ${job.name}',
                    isSelected: isSelected,
                    onTap: () => provider.selectJob(job),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTypeGrid(InterviewProvider provider) {
    if (provider.interviewTypes.isEmpty) {
      return const SizedBox();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: provider.interviewTypes.map((type) {
        final isSelected = provider.selectedType?.id == type.id;
        final langBadge = type.lang == 'en' ? '🇬🇧' : '🇨🇳';
        return _ChoiceChip(
          label: '$langBadge ${type.name}',
          isSelected: isSelected,
          onTap: () => provider.selectType(type),
        );
      }).toList(),
    );
  }

  Widget _buildDifficultyRow(InterviewProvider provider) {
    if (provider.difficulties.isEmpty) return const SizedBox();

    return Row(
      children: provider.difficulties.map((d) {
        final isSelected = provider.selectedDifficulty?.id == d.id;
        final stars = '⭐' * d.level;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => provider.selectDifficulty(d),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF8B5CF6).withValues(alpha: 0.15)
                      : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF8B5CF6)
                        : const Color(0xFF334155),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      stars,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d.name,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFFF1F5F9)
                            : const Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildResumeInput(InterviewProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: TextField(
        maxLines: 3,
        maxLength: 500,
        decoration: const InputDecoration(
          hintText: '粘贴你的简历要点...\n例如：3年Java开发经验，熟悉Spring Boot、微服务架构',
          hintStyle: TextStyle(color: Color(0xFF475569), fontSize: 13),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(14),
          counterStyle: TextStyle(color: Color(0xFF475569), fontSize: 11),
        ),
        style: const TextStyle(color: Color(0xFFF1F5F9), fontSize: 14),
        onChanged: provider.setResume,
      ),
    );
  }

  void _startInterview(BuildContext context, InterviewProvider provider) {
    if (provider.selectedJob == null) {
      _showSnackBar(context, '请选择一个岗位');
      return;
    }
    if (provider.selectedType == null) {
      _showSnackBar(context, '请选择面试类型');
      return;
    }
    provider.startInterview();
    // 切换到面试页
    final home = context.findAncestorStateOfType<_HomePageState>();
    // 实际项目中用路由
  }

  void _showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }
}

/// 选择芯片组件
class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF8B5CF6).withValues(alpha: 0.15)
              : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF8B5CF6) : const Color(0xFF334155),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFFF1F5F9) : const Color(0xFF94A3B8),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

// 引用主文件中的 HomePage
typedef _HomePageState = dynamic;
