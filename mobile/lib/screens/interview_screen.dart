import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../interview_provider.dart';
import '../models.dart';
import 'evaluate_screen.dart';

/// 面试对话页面
class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InterviewProvider>(
      builder: (context, provider, _) {
        if (!provider.isInterviewStarted) {
          return _buildNotStarted();
        }

        final jobIcon = provider.selectedJob?.icon ?? '💼';
        final jobName = provider.selectedJob?.name ?? '';
        final typeName = provider.selectedType?.name ?? '';

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Text(jobIcon, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jobName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      typeName,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              // 评分按钮
              if (provider.messages.where((m) => m.role == 'user').length >= 2)
                IconButton(
                  icon: const Icon(Icons.leaderboard_outlined),
                  tooltip: '查看评分',
                  onPressed: () async {
                    final result = await provider.evaluate();
                    if (result != null && context.mounted) {
                      _scrollToBottom();
                    }
                  },
                ),
              // 自动朗读开关
              IconButton(
                icon: Icon(
                  provider.autoSpeak ? Icons.volume_up : Icons.volume_off,
                  color: provider.autoSpeak ? null : const Color(0xFF64748B),
                ),
                tooltip: '自动朗读',
                onPressed: provider.toggleAutoSpeak,
              ),
            ],
          ),
          body: Column(
            children: [
              // 面试状态栏
              _buildStatusBar(provider),
              // 错误提示
              if (provider.error != null) _buildErrorBar(provider),
              // 消息列表
              Expanded(
                child: provider.messages.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.messages.length,
                        itemBuilder: (context, i) {
                          final msg = provider.messages[i];
                          return _MessageBubble(
                            message: msg,
                            onSpeak: provider.selectedType?.lang == 'en'
                                ? () => provider.speak(msg.content)
                                : null,
                          );
                        },
                      ),
              ),
              // 加载指示
              if (provider.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF8B5CF6),
                    ),
                  ),
                ),
              // 输入区
              _buildInputArea(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotStarted() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('面试', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎯', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 20),
            const Text(
              '还没开始面试',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '请先在「准备」页面选择岗位和面试类型',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(InterviewProvider provider) {
    final userMessageCount =
        provider.messages.where((m) => m.role == 'user').length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFF1E293B),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fiber_manual_record, size: 8, color: Color(0xFF22C55E)),
                SizedBox(width: 4),
                Text(
                  '进行中',
                  style: TextStyle(color: Color(0xFF22C55E), fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '已回答 $userMessageCount 个问题',
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
          const Spacer(),
          // 结束面试按钮
          GestureDetector(
            onTap: () => _endInterview(context, provider),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.stop_circle_outlined, size: 12, color: Color(0xFFEF4444)),
                  SizedBox(width: 4),
                  Text('结束', style: TextStyle(color: Color(0xFFEF4444), fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBar(InterviewProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF7F1D1D),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFFCA5A5), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              provider.error!,
              style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: provider.clearError,
            child: const Icon(Icons.close, color: Color(0xFFFCA5A5), size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎤', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            '面试已开始',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              '等待面试官提问，准备好后回答即可',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(InterviewProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        border: Border(top: BorderSide(color: Color(0xFF334155))),
      ),
      child: Row(
        children: [
          // 语音输入
          GestureDetector(
            onLongPress: () => provider.startListening(),
            onLongPressUp: () => provider.stopListening(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: provider.isListening
                    ? const Color(0xFFEF4444).withValues(alpha: 0.2)
                    : Colors.transparent,
                border: Border.all(
                  color: provider.isListening
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF334155),
                  width: 2,
                ),
              ),
              child: Icon(
                provider.isListening ? Icons.mic : Icons.mic_none,
                color: provider.isListening
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF94A3B8),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 输入框
          Expanded(
            child: TextField(
              controller: _inputCtrl,
              enabled: !provider.isLoading,
              decoration: InputDecoration(
                hintText: provider.isListening
                    ? '🎤 正在听...'
                    : '输入你的回答...',
                hintStyle: TextStyle(
                  color: provider.isListening
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF64748B),
                ),
                filled: true,
                fillColor: const Color(0xFF0F172A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              style: const TextStyle(color: Color(0xFFF1F5F9), fontSize: 15),
              textInputAction: TextInputAction.send,
              onSubmitted: (text) {
                if (text.trim().isNotEmpty) {
                  provider.sendMessage(text);
                  _inputCtrl.clear();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          // 发送按钮
          GestureDetector(
            onTap: () {
              final text = _inputCtrl.text;
              if (text.trim().isNotEmpty && !provider.isLoading) {
                provider.sendMessage(text);
                _inputCtrl.clear();
              }
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: provider.isLoading
                    ? const Color(0xFF334155)
                    : const Color(0xFF8B5CF6),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _endInterview(BuildContext context, InterviewProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('结束面试？'),
        content: const Text('面试结束后将自动生成评估报告。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('继续面试'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.evaluate();
              if (context.mounted) {
                // 切换到评分页
              }
            },
            child: const Text('结束并评分'),
          ),
        ],
      ),
    );
  }
}

/// 消息气泡
class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onSpeak;

  const _MessageBubble({
    required this.message,
    this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF8B5CF6),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🎯', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser
                    ? const Color(0xFF8B5CF6)
                    : const Color(0xFF1E293B),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content,
                    style: const TextStyle(
                      color: Color(0xFFF1F5F9),
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  // 评分标签
                  if (message.score != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '⭐ ${message.score!.toStringAsFixed(0)}/10'
                          '${message.scoreFeedback != null ? ' — ${message.scoreFeedback}' : ''}',
                          style: const TextStyle(
                            color: Color(0xFFF59E0B),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  // 建议标签
                  if (message.suggestion != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF22D3EE).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lightbulb_outline,
                                size: 12, color: Color(0xFF22D3EE)),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                message.suggestion!,
                                style: const TextStyle(
                                  color: Color(0xFF22D3EE),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // 朗读按钮（仅英文面试的 AI 消息）
                  if (!isUser && onSpeak != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: GestureDetector(
                        onTap: onSpeak,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.volume_up,
                                  size: 12, color: Color(0xFF94A3B8)),
                              SizedBox(width: 4),
                              Text(
                                '朗读',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF8B5CF6),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('👤', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
