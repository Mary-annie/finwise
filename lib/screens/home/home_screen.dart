import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../models/models.dart';
import '../expenses/add_expense_sheet.dart';
import '../insights/insights_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<AppProvider>(
          builder: (context, provider, _) {
            return CustomScrollView(
              slivers: [
                _buildAppBar(context, provider),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 8),
                      _BalanceCard(provider: provider),
                      const SizedBox(height: 20),
                      _SpendingChart(provider: provider),
                      const SizedBox(height: 24),
                      _BudgetOverview(provider: provider),
                      const SizedBox(height: 24),
                      _InsightsBanner(provider: provider),
                      const SizedBox(height: 24),
                      _RecentExpenses(provider: provider),
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: _AddButton(),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, AppProvider provider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SliverAppBar(
      floating: true,
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      titleSpacing: 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Good ${_greeting()},', style: Theme.of(context).textTheme.bodyMedium),
          Text(provider.userName, style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
      actions: [
        AppBadge(
          count: provider.unreadInsights,
          child: IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InsightsScreen())),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

// ── Balance Card ──────────────────────────────────────────────────────────────
class _BalanceCard extends StatelessWidget {
  final AppProvider provider;
  const _BalanceCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final net = provider.netBalanceThisMonth;
    final isPositive = net >= 0;
    return GradientCard(
      colors: isPositive ? AppColors.gradientPrimary : AppColors.gradientError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Balance', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: Text(DateFormat('MMMM yyyy').format(DateTime.now()),
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(fmtCurrency(net.abs()),
              style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(isPositive ? 'You\'re on track this month! 🎉' : 'You\'re overspending this month',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _BalanceStat(label: 'Income', value: provider.totalIncomeThisMonth, icon: Icons.arrow_downward_rounded, positive: true)),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(child: _BalanceStat(label: 'Expenses', value: provider.totalExpensesThisMonth, icon: Icons.arrow_upward_rounded, positive: false)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final bool positive;
  const _BalanceStat({required this.label, required this.value, required this.icon, required this.positive});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(icon, color: positive ? Colors.greenAccent : Colors.redAccent, size: 16),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
              Text(fmtCurrencyShort(value), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 7-day Spending Chart ──────────────────────────────────────────────────────
class _SpendingChart extends StatelessWidget {
  final AppProvider provider;
  const _SpendingChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final data = provider.last7DaysSpending;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxVal = data.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: 'This Week', actionLabel: 'View All'),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                maxY: maxVal * 1.3,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxVal / 3,
                  getDrawingHorizontalLine: (_) => FlLine(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = data[value.toInt()].key;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(DateFormat('E').format(day),
                              style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(data.length, (i) {
                  final isToday = i == data.length - 1;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].value,
                        width: 28,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        gradient: LinearGradient(
                          colors: isToday
                              ? AppColors.gradientPrimary
                              : [AppColors.primary.withValues(alpha: 0.35), AppColors.primary.withValues(alpha: 0.2)],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                    ],
                  );
                }),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                      fmtCurrency(rod.toY),
                      const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Budget Overview ───────────────────────────────────────────────────────────
class _BudgetOverview extends StatelessWidget {
  final AppProvider provider;
  const _BudgetOverview({required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.budgets.isEmpty) return const SizedBox.shrink();
    final top3 = provider.budgets.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Budgets', actionLabel: 'See All', onAction: () {/* navigate */}),
        const SizedBox(height: 12),
        ...top3.map((b) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _BudgetRow(budget: b, provider: provider),
        )),
      ],
    );
  }
}

class _BudgetRow extends StatelessWidget {
  final Budget budget;
  final AppProvider provider;
  const _BudgetRow({required this.budget, required this.provider});

  @override
  Widget build(BuildContext context) {
    final spent = provider.spentForBudget(budget);
    final pct = provider.budgetUsagePercent(budget);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: budget.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                child: Icon(budget.category.icon, color: budget.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(budget.name, style: Theme.of(context).textTheme.titleSmall)),
              Text('${fmtCurrencyShort(spent)} / ${fmtCurrencyShort(budget.limit)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          BudgetProgressBar(progress: pct, color: budget.color),
        ],
      ),
    );
  }
}

// ── Insights Banner ───────────────────────────────────────────────────────────
class _InsightsBanner extends StatelessWidget {
  final AppProvider provider;
  const _InsightsBanner({required this.provider});

  @override
  Widget build(BuildContext context) {
    final unread = provider.insights.where((i) => !i.isRead).toList();
    if (unread.isEmpty) return const SizedBox.shrink();
    final top = unread.first;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InsightsScreen())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [top.severityColor.withValues(alpha: 0.15), top.severityColor.withValues(alpha: 0.05)]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: top.severityColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(top.severityIcon, color: top.severityColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(top.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(top.message, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (unread.length > 1) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: top.severityColor, borderRadius: BorderRadius.circular(10)),
                child: Text('+${unread.length - 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: top.severityColor),
          ],
        ),
      ),
    );
  }
}

// ── Recent Expenses ───────────────────────────────────────────────────────────
class _RecentExpenses extends StatelessWidget {
  final AppProvider provider;
  const _RecentExpenses({required this.provider});

  @override
  Widget build(BuildContext context) {
    final recent = provider.recentExpenses.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Recent Transactions', actionLabel: 'View All'),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          EmptyState(icon: Icons.receipt_long_rounded, title: 'No Expenses Yet', subtitle: 'Tap + to log your first transaction')
        else
          ...recent.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ExpenseTile(expense: e),
          )),
      ],
    );
  }
}

// ── FAB ───────────────────────────────────────────────────────────────────────
class _AddButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.gradientPrimary),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddExpenseSheet(),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text('Add', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
