import '../models/models.dart';

/// Pure-logic AI service that analyses spending patterns and generates
/// contextual insights, warnings, and tips without any network dependency.
/// In production, replace the rule-based logic with calls to an LLM endpoint.
class AIService {
  AIService._();

  static List<AIInsight> generateInsights({
    required List<Expense> expenses,
    required List<Budget> budgets,
    required List<Goal> goals,
    required double monthlyIncome,
  }) {
    final insights = <AIInsight>[];
    final now = DateTime.now();

    // 1. Budget overspending alerts
    for (final budget in budgets) {
      final spent = _spentForBudget(expenses, budget, now);
      final pct = spent / budget.limit;

      if (pct >= 1.0) {
        insights.add(AIInsight(
          type: InsightType.overspending,
          severity: InsightSeverity.danger,
          title: '🚨 Budget Exceeded: ${budget.name}',
          message: 'You\'ve spent \$${spent.toStringAsFixed(0)} out of your \$${budget.limit.toStringAsFixed(0)} '
              '${budget.name} budget this month — that\'s ${((pct - 1) * 100).toStringAsFixed(0)}% over. '
              'Consider cutting back or adjusting your budget.',
          actionLabel: 'View Budget',
        ));
      } else if (pct >= 0.8) {
        insights.add(AIInsight(
          type: InsightType.budgetWarning,
          severity: InsightSeverity.warning,
          title: '⚠️ ${budget.name} Budget at ${(pct * 100).toStringAsFixed(0)}%',
          message: 'You\'ve used \$${spent.toStringAsFixed(0)} of your \$${budget.limit.toStringAsFixed(0)} budget. '
              'Only \$${(budget.limit - spent).toStringAsFixed(0)} left for the rest of the month.',
          actionLabel: 'See Details',
        ));
      }
    }

    // 2. Underspending tip (savings opportunity)
    for (final budget in budgets) {
      final spent = _spentForBudget(expenses, budget, now);
      final pct = spent / budget.limit;
      final dayOfMonth = now.day;
      final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
      final expectedPct = dayOfMonth / daysInMonth;

      if (pct < expectedPct * 0.4 && dayOfMonth > 10) {
        final surplus = budget.limit - spent;
        insights.add(AIInsight(
          type: InsightType.underspending,
          severity: InsightSeverity.positive,
          title: '✨ ${budget.name} Surplus: \$${surplus.toStringAsFixed(0)}',
          message: 'You\'re tracking well under your ${budget.name} budget! '
              'You could redirect \$${(surplus * 0.5).toStringAsFixed(0)} toward one of your goals.',
          actionLabel: 'Add to Goal',
        ));
      }
    }

    // 3. Goal milestone alerts
    for (final goal in goals) {
      if (goal.isCompleted) continue;
      final pct = goal.progress;

      if (pct >= 0.9) {
        insights.add(AIInsight(
          type: InsightType.goalAlert,
          severity: InsightSeverity.positive,
          title: '🎯 Almost there: ${goal.name}!',
          message: 'You\'re ${(pct * 100).toStringAsFixed(0)}% of the way to your "${goal.name}" goal. '
              'Just \$${goal.remaining.toStringAsFixed(0)} more to go!',
          actionLabel: 'Add Funds',
        ));
      } else if (goal.daysRemaining < 30 && pct < 0.7) {
        insights.add(AIInsight(
          type: InsightType.goalAlert,
          severity: InsightSeverity.warning,
          title: '⏰ Goal Deadline Approaching: ${goal.name}',
          message: '${goal.daysRemaining} days left for "${goal.name}" but you\'re only at '
              '${(pct * 100).toStringAsFixed(0)}%. You\'d need to add '
              '\$${goal.suggestedMonthlyContribution.toStringAsFixed(0)}/month to stay on track.',
          actionLabel: 'Update Goal',
        ));
      }
    }

    // 4. Weekly spending recap
    final weekSpend = _weeklySpend(expenses, now);
    final prevWeekSpend = _weeklySpend(expenses, now.subtract(const Duration(days: 7)));
    if (prevWeekSpend > 0 && weekSpend > 0) {
      final delta = ((weekSpend - prevWeekSpend) / prevWeekSpend * 100);
      if (delta > 15) {
        insights.add(AIInsight(
          type: InsightType.weeklyRecap,
          severity: InsightSeverity.warning,
          title: '📊 Weekly Spend Up ${delta.abs().toStringAsFixed(0)}%',
          message: 'You spent \$${weekSpend.toStringAsFixed(0)} this week vs '
              '\$${prevWeekSpend.toStringAsFixed(0)} last week. '
              'Your biggest category was ${_topCategory(expenses, now)}.',
          actionLabel: 'View Breakdown',
        ));
      } else if (delta < -15) {
        insights.add(AIInsight(
          type: InsightType.weeklyRecap,
          severity: InsightSeverity.positive,
          title: '🎉 Great Week! Spend Down ${delta.abs().toStringAsFixed(0)}%',
          message: 'You spent \$${weekSpend.toStringAsFixed(0)} this week, saving '
              '\$${(prevWeekSpend - weekSpend).toStringAsFixed(0)} compared to last week. Keep it up!',
        ));
      }
    }

    // 5. Savings rate tip
    final monthExpenses = _monthlyExpenses(expenses, now);
    if (monthlyIncome > 0 && monthExpenses > 0) {
      final savingsRate = 1 - (monthExpenses / monthlyIncome);
      if (savingsRate < 0.1) {
        insights.add(AIInsight(
          type: InsightType.savingsTip,
          severity: InsightSeverity.warning,
          title: '💡 Savings Rate is Low',
          message: 'You\'re saving about ${(savingsRate * 100).toStringAsFixed(0)}% of your income. '
              'Financial experts recommend saving at least 20%. '
              'Try the 50/30/20 rule: 50% needs, 30% wants, 20% savings.',
          actionLabel: 'Learn More',
        ));
      } else if (savingsRate >= 0.2) {
        insights.add(AIInsight(
          type: InsightType.savingsTip,
          severity: InsightSeverity.positive,
          title: '💪 Excellent Savings Rate!',
          message: 'You\'re saving ${(savingsRate * 100).toStringAsFixed(0)}% of your income this month. '
              'You\'re well on your way to financial freedom!',
        ));
      }
    }

    // 6. Recurring expense reminder
    final recurring = expenses.where((e) => e.isRecurring).length;
    if (recurring > 0) {
      final totalRecurring = expenses.where((e) => e.isRecurring).fold<double>(0, (s, e) => s + e.amount);
      insights.add(AIInsight(
        type: InsightType.savingsTip,
        severity: InsightSeverity.info,
        title: '🔄 $recurring Recurring Expenses: \$${totalRecurring.toStringAsFixed(0)}/mo',
        message: 'Review your subscriptions and recurring charges. '
            'Cancelling unused ones could save you significant money each year.',
        actionLabel: 'Review',
      ));
    }

    return insights;
  }

  static double _spentForBudget(List<Expense> expenses, Budget budget, DateTime now) {
    return expenses.where((e) {
      if (e.category != budget.category) return false;
      return switch (budget.period) {
        BudgetPeriod.monthly => e.date.year == now.year && e.date.month == now.month,
        BudgetPeriod.weekly  => e.date.isAfter(now.subtract(Duration(days: now.weekday - 1))),
        BudgetPeriod.yearly  => e.date.year == now.year,
      };
    }).fold(0, (s, e) => s + e.amount);
  }

  static double _weeklySpend(List<Expense> expenses, DateTime ref) {
    final start = ref.subtract(Duration(days: ref.weekday - 1));
    return expenses
        .where((e) => e.category != ExpenseCategory.income && e.date.isAfter(start) && e.date.isBefore(ref))
        .fold(0, (s, e) => s + e.amount);
  }

  static double _monthlyExpenses(List<Expense> expenses, DateTime now) {
    return expenses
        .where((e) => e.category != ExpenseCategory.income &&
            e.date.year == now.year && e.date.month == now.month)
        .fold(0, (s, e) => s + e.amount);
  }

  static String _topCategory(List<Expense> expenses, DateTime now) {
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final map = <ExpenseCategory, double>{};
    for (final e in expenses) {
      if (e.category == ExpenseCategory.income) continue;
      if (e.date.isBefore(weekStart)) continue;
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    if (map.isEmpty) return 'General';
    return map.entries.reduce((a, b) => a.value > b.value ? a : b).key.label;
  }

  /// Generates a contextual chat-style message for the AI assistant.
  static String chatResponse(String query, {
    required double totalExpenses,
    required double monthlyIncome,
    required List<Budget> budgets,
    required List<Goal> goals,
  }) {
    final q = query.toLowerCase();

    if (q.contains('budget') || q.contains('spend')) {
      final overBudget = budgets.where((b) => false).length; // simplified
      return 'Based on your current spending, you\'ve used '
          '\$${totalExpenses.toStringAsFixed(0)} this month against a monthly income of '
          '\$${monthlyIncome.toStringAsFixed(0)}. '
          'Your savings rate is ${((1 - totalExpenses / monthlyIncome) * 100).clamp(0, 100).toStringAsFixed(1)}%. '
          'I\'d recommend reviewing your top spending categories.';
    }

    if (q.contains('goal') || q.contains('save')) {
      final activeGoals = goals.where((g) => g.status == GoalStatus.active).length;
      return 'You have $activeGoals active savings goals. '
          'To stay on track, consider automating transfers on payday. '
          'Even small consistent contributions compound significantly over time.';
    }

    if (q.contains('tip') || q.contains('advice') || q.contains('help')) {
      return '💡 Here\'s my top tip for you: The 24-hour rule — wait a day before any non-essential purchase over \$50. '
          'This simple habit can reduce impulse spending by up to 30%. '
          'Also, try the envelope method for categories where you tend to overspend.';
    }

    return 'I can help you analyse your spending patterns, track budgets, and optimise your savings. '
        'Try asking me about your budget performance, goal progress, or saving tips!';
  }
}
