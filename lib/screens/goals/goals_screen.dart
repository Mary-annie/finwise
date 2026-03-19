import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Goals'),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
            onPressed: () => _showAddGoalSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<AppProvider>(builder: (context, provider, _) {
        if (provider.goals.isEmpty) {
          return EmptyState(
            icon: Icons.emoji_events_rounded,
            title: 'Set Your First Goal',
            subtitle: 'Define savings targets and track your progress toward them',
            actionLabel: 'Create Goal',
            onAction: () => _showAddGoalSheet(context),
          );
        }

        final active    = provider.goals.where((g) => g.status == GoalStatus.active).toList();
        final completed = provider.goals.where((g) => g.isCompleted).toList();

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverToBoxAdapter(child: _GoalsSummary(provider: provider)),
            ),
            if (active.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Text('Active Goals', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GoalCard(goal: active[i], provider: provider),
                    ),
                    childCount: active.length,
                  ),
                ),
              ),
            ],
            if (completed.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Text('Completed 🎉', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GoalCard(goal: completed[i], provider: provider),
                    ),
                    childCount: completed.length,
                  ),
                ),
              ),
            ],
            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        );
      }),
    );
  }

  void _showAddGoalSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddGoalSheet(),
    );
  }
}

// ── Goals Summary ─────────────────────────────────────────────────────────────
class _GoalsSummary extends StatelessWidget {
  final AppProvider provider;
  const _GoalsSummary({required this.provider});

  @override
  Widget build(BuildContext context) {
    final totalTarget = provider.goals.fold<double>(0, (s, g) => s + g.targetAmount);
    final totalSaved  = provider.goals.fold<double>(0, (s, g) => s + g.savedAmount);
    final pct = totalTarget > 0 ? (totalSaved / totalTarget) : 0.0;

    return GradientCard(
      colors: AppColors.gradientSuccess,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Saved', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(fmtCurrency(totalSaved),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text('of ${fmtCurrency(totalTarget)} across ${provider.goals.length} goals',
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          SizedBox(
            width: 80, height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: pct.toDouble(),
                  strokeWidth: 8,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
                Text('${(pct * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Goal Card ─────────────────────────────────────────────────────────────────
class _GoalCard extends StatelessWidget {
  final Goal goal;
  final AppProvider provider;
  const _GoalCard({required this.goal, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDone = goal.isCompleted;
    final daysLeft = goal.daysRemaining;
    final urgentColor = daysLeft < 30 && !isDone ? AppColors.warning : AppColors.primary;

    return GlassCard(
      onTap: () => _showDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(goal.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      isDone ? '🎉 Goal Achieved!' : '${daysLeft > 0 ? daysLeft : 0} days remaining',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDone ? AppColors.success : urgentColor,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton(
                icon: const Icon(Icons.more_vert_rounded, size: 18),
                itemBuilder: (_) => [
                  if (!isDone)
                    const PopupMenuItem(value: 'contribute', child: Row(children: [Icon(Icons.add_circle_outline_rounded, size: 16), SizedBox(width: 8), Text('Add Funds')])),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [Icon(Icons.delete_rounded, size: 16, color: AppColors.error), const SizedBox(width: 8), const Text('Delete', style: TextStyle(color: AppColors.error))]),
                  ),
                ],
                onSelected: (v) {
                  if (v == 'contribute') _showContribute(context);
                  if (v == 'delete') context.read<AppProvider>().deleteGoal(goal.id);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress bar
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: goal.progress.clamp(0.0, 1.0),
                  minHeight: 12,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(isDone ? AppColors.success : AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${fmtCurrency(goal.savedAmount)} saved',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              Text('${(goal.progress * 100).clamp(0, 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
              Text('Target: ${fmtCurrency(goal.targetAmount)}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),

          if (!isDone) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text('Monthly needed', style: Theme.of(context).textTheme.labelSmall),
                        const SizedBox(height: 2),
                        Text(fmtCurrency(goal.suggestedMonthlyContribution),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showContribute(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('Add Funds', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showContribute(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContributeSheet(goal: goal),
    );
  }

  void _showDetail(BuildContext context) {
    // Could navigate to a full goal detail screen
  }
}

// ── Contribute Sheet ──────────────────────────────────────────────────────────
class _ContributeSheet extends StatefulWidget {
  final Goal goal;
  const _ContributeSheet({required this.goal});

  @override
  State<_ContributeSheet> createState() => _ContributeSheetState();
}

class _ContributeSheetState extends State<_ContributeSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl   = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text(widget.goal.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Add to ${widget.goal.name}', style: Theme.of(context).textTheme.headlineSmall),
                      Text('${fmtCurrency(widget.goal.remaining)} remaining', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary)),
                    ]),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                decoration: const InputDecoration(hintText: 'Amount to add (\$)', prefixIcon: Icon(Icons.attach_money_rounded)),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              TextField(controller: _noteCtrl, decoration: const InputDecoration(hintText: 'Note (optional)', prefixIcon: Icon(Icons.notes_rounded))),

              // Quick amounts
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [50, 100, 200, 500].map((v) => ActionChip(
                  label: Text('\$$v'),
                  onPressed: () => setState(() => _amountCtrl.text = v.toString()),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                )).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Add Funds'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) return;
    context.read<AppProvider>().addGoalContribution(widget.goal.id, amount, note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim());
    Navigator.pop(context);
  }
}

// ── Add Goal Sheet ────────────────────────────────────────────────────────────
class _AddGoalSheet extends StatefulWidget {
  const _AddGoalSheet();

  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  final _nameCtrl   = TextEditingController();
  final _targetCtrl = TextEditingController();
  String _emoji = '🎯';
  DateTime _targetDate = DateTime.now().add(const Duration(days: 180));
  GoalType _type = GoalType.savings;

  static const _emojis = ['🎯', '🏖️', '💻', '🚗', '🏠', '💍', '🛡️', '📚', '✈️', '💰', '🏋️', '🎓'];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('New Goal', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 24),

              // Emoji picker
              Text('Pick an icon', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _emojis.map((e) => GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: _emoji == e ? AppColors.primary.withValues(alpha: 0.2) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _emoji == e ? AppColors.primary : Colors.transparent),
                      ),
                      child: Center(child: Text(e, style: const TextStyle(fontSize: 24))),
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 20),

              TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Goal name', prefixIcon: Icon(Icons.flag_rounded)), textCapitalization: TextCapitalization.sentences),
              const SizedBox(height: 16),
              TextField(
                controller: _targetCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                decoration: const InputDecoration(hintText: 'Target amount (\$)', prefixIcon: Icon(Icons.attach_money_rounded)),
              ),
              const SizedBox(height: 20),

              Text('Goal Type', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: GoalType.values.map((t) => ChoiceChip(
                  label: Text(t.name.toUpperCase(), style: const TextStyle(fontSize: 11)),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(color: _type == t ? Colors.white : null),
                )).toList(),
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Target Date', style: TextStyle(fontSize: 11, color: AppColors.primary)),
                          Text(DateFormat('MMM d, yyyy').format(_targetDate), style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: _save, child: const Text('Create Goal')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context, initialDate: _targetDate,
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (d != null) setState(() => _targetDate = d);
  }

  void _save() {
    final target = double.tryParse(_targetCtrl.text);
    final name = _nameCtrl.text.trim();
    if (target == null || target <= 0 || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all fields')));
      return;
    }
    context.read<AppProvider>().addGoal(Goal(name: name, emoji: _emoji, targetAmount: target, targetDate: _targetDate, type: _type));
    Navigator.pop(context);
  }
}
