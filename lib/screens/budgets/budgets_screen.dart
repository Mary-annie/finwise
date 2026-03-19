import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
            onPressed: () => _showAddBudgetSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.budgets.isEmpty) {
            return EmptyState(
              icon: Icons.pie_chart_outline_rounded,
              title: 'No Budgets Yet',
              subtitle: 'Create budgets to track your spending by category',
              actionLabel: 'Create Budget',
              onAction: () => _showAddBudgetSheet(context),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverToBoxAdapter(child: _MonthSummary(provider: provider)),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _BudgetCard(budget: provider.budgets[i], provider: provider),
                    ),
                    childCount: provider.budgets.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddBudgetSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddBudgetSheet(),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  final AppProvider provider;
  const _MonthSummary({required this.provider});

  @override
  Widget build(BuildContext context) {
    final total = provider.budgets.fold<double>(0, (s, b) => s + b.limit);
    final spent = provider.totalExpensesThisMonth;
    final pct = total > 0 ? (spent / total).clamp(0.0, 1.0) : 0.0;
    return GradientCard(
      colors: AppColors.gradientPrimary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total Budget Overview', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
          const SizedBox(height: 4),
          Text('${fmtCurrency(spent)} / ${fmtCurrency(total)}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(pct >= 0.9 ? AppColors.error : Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text('${(pct * 100).toStringAsFixed(0)}% of monthly budget used',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  final AppProvider provider;
  const _BudgetCard({required this.budget, required this.provider});

  @override
  Widget build(BuildContext context) {
    final spent    = provider.spentForBudget(budget);
    final pct      = provider.budgetUsagePercent(budget);
    final isOver   = pct >= 1.0;
    final isWarn   = pct >= 0.8 && !isOver;
    final statusColor = isOver ? AppColors.error : isWarn ? AppColors.warning : AppColors.success;

    return GlassCard(
      borderColor: isOver ? AppColors.error.withValues(alpha: 0.3) : null,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: budget.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(budget.category.icon, color: budget.color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(budget.name, style: Theme.of(context).textTheme.titleMedium),
                    Text(budget.period.name.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isOver ? 'OVER' : isWarn ? 'WARNING' : 'ON TRACK',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert_rounded, size: 18),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 16), SizedBox(width: 8), Text('Edit')])),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [Icon(Icons.delete_rounded, size: 16, color: AppColors.error), const SizedBox(width: 8), const Text('Delete', style: TextStyle(color: AppColors.error))]),
                      ),
                    ],
                    onSelected: (v) {
                      if (v == 'delete') context.read<AppProvider>().deleteBudget(budget.id);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          BudgetProgressBar(progress: pct, color: budget.color, height: 10),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Spent: ${fmtCurrency(spent)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              Text('Remaining: ${fmtCurrency((budget.limit - spent).clamp(0, double.infinity))}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isOver ? AppColors.error : null,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddBudgetSheet extends StatefulWidget {
  const _AddBudgetSheet();

  @override
  State<_AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<_AddBudgetSheet> {
  final _nameCtrl  = TextEditingController();
  final _limitCtrl = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.food;
  BudgetPeriod    _period   = BudgetPeriod.monthly;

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
              Text('New Budget', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 24),
              TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Budget name', prefixIcon: Icon(Icons.label_rounded))),
              const SizedBox(height: 16),
              TextField(
                controller: _limitCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                decoration: const InputDecoration(hintText: 'Monthly limit (\$)', prefixIcon: Icon(Icons.attach_money_rounded)),
              ),
              const SizedBox(height: 20),
              Text('Category', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: ExpenseCategory.values
                    .where((c) => c != ExpenseCategory.income && c != ExpenseCategory.savings)
                    .map((c) => CategoryChip(category: c, selected: _category == c, onTap: () => setState(() => _category = c)))
                    .toList(),
              ),
              const SizedBox(height: 20),
              Text('Period', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              SegmentedButton<BudgetPeriod>(
                segments: BudgetPeriod.values.map((p) => ButtonSegment(value: p, label: Text(p.name.toUpperCase()))).toList(),
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Create Budget'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final limit = double.tryParse(_limitCtrl.text);
    if (limit == null || limit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid limit')));
      return;
    }
    final name = _nameCtrl.text.trim().isEmpty ? _category.label : _nameCtrl.text.trim();
    context.read<AppProvider>().addBudget(Budget(name: name, limit: limit, category: _category, period: _period));
    Navigator.pop(context);
  }
}
