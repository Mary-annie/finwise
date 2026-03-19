import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../models/models.dart';
import '../../services/ai_service.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final _chatCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _chatTyping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().markAllInsightsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AI Insights'),
          bottom: TabBar(
            tabs: const [Tab(text: 'Alerts'), Tab(text: 'Ask FinWise')],
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
          ),
        ),
        body: TabBarView(
          children: [
            _AlertsTab(),
            _ChatTab(
              messages: _messages,
              chatCtrl: _chatCtrl,
              scrollCtrl: _scrollCtrl,
              typing: _chatTyping,
              onSend: _sendChat,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendChat(String message) async {
    if (message.trim().isEmpty) return;
    _chatCtrl.clear();
    setState(() {
      _messages.add(_ChatMessage(text: message, isUser: true));
      _chatTyping = true;
    });
    _scroll();
    await Future.delayed(const Duration(milliseconds: 1200));
    final provider = context.read<AppProvider>();
    final response = AIService.chatResponse(
      message,
      totalExpenses: provider.totalExpensesThisMonth,
      monthlyIncome: provider.monthlyIncome,
      budgets: provider.budgets,
      goals: provider.goals,
    );
    if (mounted) {
      setState(() {
        _chatTyping = false;
        _messages.add(_ChatMessage(text: response, isUser: false));
      });
      _scroll();
    }
  }

  void _scroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }
}

class _AlertsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      if (provider.insights.isEmpty) {
        return const EmptyState(
          icon: Icons.lightbulb_outline_rounded,
          title: 'No Insights Yet',
          subtitle: 'Add some expenses and budgets and I\'ll analyse your spending patterns.',
        );
      }

      // Group by severity
      final danger   = provider.insights.where((i) => i.severity == InsightSeverity.danger).toList();
      final warnings = provider.insights.where((i) => i.severity == InsightSeverity.warning).toList();
      final positive = provider.insights.where((i) => i.severity == InsightSeverity.positive).toList();
      final info     = provider.insights.where((i) => i.severity == InsightSeverity.info).toList();

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          if (danger.isNotEmpty) ...[
            _SectionLabel('🚨 Action Required', AppColors.error),
            ...danger.map((i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InsightCard(insight: i))),
            const SizedBox(height: 8),
          ],
          if (warnings.isNotEmpty) ...[
            _SectionLabel('⚠️ Warnings', AppColors.warning),
            ...warnings.map((i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InsightCard(insight: i))),
            const SizedBox(height: 8),
          ],
          if (positive.isNotEmpty) ...[
            _SectionLabel('✅ Good News', AppColors.success),
            ...positive.map((i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InsightCard(insight: i))),
            const SizedBox(height: 8),
          ],
          if (info.isNotEmpty) ...[
            _SectionLabel('💡 Tips & Reminders', AppColors.info),
            ...info.map((i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: InsightCard(insight: i))),
          ],
        ],
      );
    });
  }
}

Widget _SectionLabel(String label, Color color) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
);

class _ChatMessage {
  final String text;
  final bool isUser;
  _ChatMessage({required this.text, required this.isUser});
}

class _ChatTab extends StatelessWidget {
  final List<_ChatMessage> messages;
  final TextEditingController chatCtrl;
  final ScrollController scrollCtrl;
  final bool typing;
  final ValueChanged<String> onSend;

  const _ChatTab({required this.messages, required this.chatCtrl, required this.scrollCtrl, required this.typing, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? _EmptyChat()
              : ListView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.all(20),
                  itemCount: messages.length + (typing ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (typing && i == messages.length) return _TypingBubble();
                    final msg = messages[i];
                    return _Bubble(text: msg.text, isUser: msg.isUser);
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border(top: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: chatCtrl,
                  decoration: InputDecoration(
                    hintText: 'Ask about your finances…',
                    filled: true,
                    fillColor: isDark ? AppColors.darkCard : AppColors.lightBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  onSubmitted: onSend,
                  textInputAction: TextInputAction.send,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => onSend(chatCtrl.text),
                child: Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyChat extends StatelessWidget {
  final _suggestions = const [
    '💬 How am I doing with my budget?',
    '🎯 Am I on track for my goals?',
    '💡 Give me a savings tip',
    '📊 Analyse my spending',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 20),
        Container(
          width: 72, height: 72,
          margin: const EdgeInsets.symmetric(horizontal: 140),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: AppColors.gradientPrimary),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 36),
        ),
        const SizedBox(height: 16),
        Text('Ask FinWise AI', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Get personalised insights about your spending, budgets, and goals.',
            style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        Text('Try asking:', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 12),
        ..._suggestions.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () {
              // handled upstream
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Text(s, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.primary)),
            ),
          ),
        )),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool isUser;
  const _Bubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          gradient: isUser ? const LinearGradient(colors: AppColors.gradientPrimary) : null,
          color: isUser ? null : (Theme.of(context).brightness == Brightness.dark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: isUser ? null : Border.all(color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: isUser ? Colors.white : null),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(4)),
          border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 7, height: 7,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.6 + i * 0.2), shape: BoxShape.circle),
          )),
        ),
      ),
    );
  }
}
