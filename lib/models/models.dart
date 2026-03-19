import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';

const _uuid = Uuid();

// ─── Expense Category ────────────────────────────────────────────────────────

enum ExpenseCategory {
  food,
  transport,
  shopping,
  entertainment,
  health,
  bills,
  savings,
  income,
  other;

  String get label => switch (this) {
    food          => 'Food & Dining',
    transport     => 'Transport',
    shopping      => 'Shopping',
    entertainment => 'Entertainment',
    health        => 'Health & Fitness',
    bills         => 'Bills & Utilities',
    savings       => 'Savings',
    income        => 'Income',
    other         => 'Other',
  };

  IconData get icon => switch (this) {
    food          => Icons.restaurant_rounded,
    transport     => Icons.directions_car_rounded,
    shopping      => Icons.shopping_bag_rounded,
    entertainment => Icons.movie_rounded,
    health        => Icons.favorite_rounded,
    bills         => Icons.receipt_long_rounded,
    savings       => Icons.savings_rounded,
    income        => Icons.account_balance_rounded,
    other         => Icons.category_rounded,
  };

  Color get color => switch (this) {
    food          => AppColors.catFood,
    transport     => AppColors.catTransport,
    shopping      => AppColors.catShopping,
    entertainment => AppColors.catEntertainment,
    health        => AppColors.catHealth,
    bills         => AppColors.catBills,
    savings       => AppColors.catSavings,
    income        => AppColors.secondary,
    other         => AppColors.catOther,
  };
}

// ─── Expense ─────────────────────────────────────────────────────────────────

class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;
  final bool isRecurring;

  Expense({
    String? id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    this.isRecurring = false,
  }) : id = id ?? _uuid.v4();

  Expense copyWith({
    String? title, double? amount, ExpenseCategory? category,
    DateTime? date, String? note, bool? isRecurring,
  }) => Expense(
    id: id,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    date: date ?? this.date,
    note: note ?? this.note,
    isRecurring: isRecurring ?? this.isRecurring,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'amount': amount,
    'category': category.name, 'date': date.toIso8601String(),
    'note': note, 'isRecurring': isRecurring,
  };

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
    id: j['id'],
    title: j['title'],
    amount: j['amount'].toDouble(),
    category: ExpenseCategory.values.byName(j['category']),
    date: DateTime.parse(j['date']),
    note: j['note'],
    isRecurring: j['isRecurring'] ?? false,
  );
}

// ─── Budget ──────────────────────────────────────────────────────────────────

enum BudgetPeriod { weekly, monthly, yearly }

class Budget {
  final String id;
  final String name;
  final double limit;
  final ExpenseCategory category;
  final BudgetPeriod period;
  final Color color;
  final DateTime createdAt;

  Budget({
    String? id,
    required this.name,
    required this.limit,
    required this.category,
    this.period = BudgetPeriod.monthly,
    Color? color,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        color = color ?? category.color,
        createdAt = createdAt ?? DateTime.now();

  Budget copyWith({
    String? name, double? limit, ExpenseCategory? category,
    BudgetPeriod? period, Color? color,
  }) => Budget(
    id: id,
    name: name ?? this.name,
    limit: limit ?? this.limit,
    category: category ?? this.category,
    period: period ?? this.period,
    color: color ?? this.color,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'limit': limit,
    'category': category.name, 'period': period.name,
    'color': color.value, 'createdAt': createdAt.toIso8601String(),
  };

  factory Budget.fromJson(Map<String, dynamic> j) => Budget(
    id: j['id'],
    name: j['name'],
    limit: j['limit'].toDouble(),
    category: ExpenseCategory.values.byName(j['category']),
    period: BudgetPeriod.values.byName(j['period']),
    color: Color(j['color']),
    createdAt: DateTime.parse(j['createdAt']),
  );
}

// ─── Goal ────────────────────────────────────────────────────────────────────

enum GoalStatus { active, completed, paused }
enum GoalType { savings, debt, purchase, emergency, investment }

class Goal {
  final String id;
  final String name;
  final String emoji;
  final double targetAmount;
  double savedAmount;
  final DateTime targetDate;
  final GoalStatus status;
  final GoalType type;
  final List<GoalContribution> contributions;
  final DateTime createdAt;

  Goal({
    String? id,
    required this.name,
    required this.emoji,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.targetDate,
    this.status = GoalStatus.active,
    this.type = GoalType.savings,
    List<GoalContribution>? contributions,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        contributions = contributions ?? [],
        createdAt = createdAt ?? DateTime.now();

  double get progress => savedAmount / targetAmount;
  double get remaining => targetAmount - savedAmount;
  bool get isCompleted => savedAmount >= targetAmount;

  int get daysRemaining => targetDate.difference(DateTime.now()).inDays;

  double get suggestedMonthlyContribution {
    final months = daysRemaining / 30;
    if (months <= 0) return remaining;
    return remaining / months;
  }

  Goal copyWith({
    String? name, String? emoji, double? targetAmount,
    double? savedAmount, DateTime? targetDate,
    GoalStatus? status, GoalType? type,
  }) => Goal(
    id: id, createdAt: createdAt,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    targetAmount: targetAmount ?? this.targetAmount,
    savedAmount: savedAmount ?? this.savedAmount,
    targetDate: targetDate ?? this.targetDate,
    status: status ?? this.status,
    type: type ?? this.type,
    contributions: contributions,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'emoji': emoji,
    'targetAmount': targetAmount, 'savedAmount': savedAmount,
    'targetDate': targetDate.toIso8601String(),
    'status': status.name, 'type': type.name,
    'contributions': contributions.map((c) => c.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
    id: j['id'], name: j['name'], emoji: j['emoji'],
    targetAmount: j['targetAmount'].toDouble(),
    savedAmount: j['savedAmount'].toDouble(),
    targetDate: DateTime.parse(j['targetDate']),
    status: GoalStatus.values.byName(j['status']),
    type: GoalType.values.byName(j['type']),
    contributions: (j['contributions'] as List).map((c) => GoalContribution.fromJson(c)).toList(),
    createdAt: DateTime.parse(j['createdAt']),
  );
}

class GoalContribution {
  final String id;
  final double amount;
  final DateTime date;
  final String? note;

  GoalContribution({String? id, required this.amount, required this.date, this.note})
      : id = id ?? _uuid.v4();

  Map<String, dynamic> toJson() => {'id': id, 'amount': amount, 'date': date.toIso8601String(), 'note': note};
  factory GoalContribution.fromJson(Map<String, dynamic> j) =>
      GoalContribution(id: j['id'], amount: j['amount'].toDouble(), date: DateTime.parse(j['date']), note: j['note']);
}

// ─── AI Insight ──────────────────────────────────────────────────────────────

enum InsightType { overspending, underspending, goalAlert, savingsTip, weeklyRecap, budgetWarning }
enum InsightSeverity { info, warning, danger, positive }

class AIInsight {
  final String id;
  final InsightType type;
  final InsightSeverity severity;
  final String title;
  final String message;
  final String? actionLabel;
  final DateTime createdAt;
  bool isRead;

  AIInsight({
    String? id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    this.actionLabel,
    DateTime? createdAt,
    this.isRead = false,
  }) : id = id ?? _uuid.v4(),
       createdAt = createdAt ?? DateTime.now();

  Color get severityColor => switch (severity) {
    InsightSeverity.info     => AppColors.info,
    InsightSeverity.warning  => AppColors.warning,
    InsightSeverity.danger   => AppColors.error,
    InsightSeverity.positive => AppColors.success,
  };

  IconData get severityIcon => switch (severity) {
    InsightSeverity.info     => Icons.lightbulb_outline_rounded,
    InsightSeverity.warning  => Icons.warning_amber_rounded,
    InsightSeverity.danger   => Icons.error_outline_rounded,
    InsightSeverity.positive => Icons.check_circle_outline_rounded,
  };
}
