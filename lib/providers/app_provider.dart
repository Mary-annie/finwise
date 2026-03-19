import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/ai_service.dart';
import '../services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  // ── State ──
  ThemeMode _themeMode = ThemeMode.dark;
  List<Expense> _expenses = [];
  List<Budget> _budgets = [];
  List<Goal> _goals = [];
  List<AIInsight> _insights = [];
  bool _isLoading = false;
  String _userName = 'Alex';
  double _monthlyIncome = 5000;

  // ── Getters ──
  ThemeMode get themeMode => _themeMode;
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Budget> get budgets => List.unmodifiable(_budgets);
  List<Goal> get goals => List.unmodifiable(_goals);
  List<AIInsight> get insights => List.unmodifiable(_insights);
  bool get isLoading => _isLoading;
  String get userName => _userName;
  double get monthlyIncome => _monthlyIncome;
  int get unreadInsights => _insights.where((i) => !i.isRead).length;

  // ── Derived ──
  double get totalExpensesThisMonth {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.category != ExpenseCategory.income &&
            e.date.year == now.year && e.date.month == now.month)
        .fold(0, (s, e) => s + e.amount);
  }

  double get totalIncomeThisMonth {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.category == ExpenseCategory.income &&
            e.date.year == now.year && e.date.month == now.month)
        .fold(0, (s, e) => s + e.amount);
  }

  double get netBalanceThisMonth => totalIncomeThisMonth - totalExpensesThisMonth;

  double spentForBudget(Budget budget) {
    final now = DateTime.now();
    return _expenses
        .where((e) {
          if (e.category != budget.category) return false;
          return switch (budget.period) {
            BudgetPeriod.monthly => e.date.year == now.year && e.date.month == now.month,
            BudgetPeriod.weekly  => e.date.isAfter(now.subtract(Duration(days: now.weekday - 1))),
            BudgetPeriod.yearly  => e.date.year == now.year,
          };
        })
        .fold(0, (s, e) => s + e.amount);
  }

  double budgetUsagePercent(Budget budget) {
    final spent = spentForBudget(budget);
    return (spent / budget.limit).clamp(0, 1);
  }

  Map<ExpenseCategory, double> get spendingByCategory {
    final now = DateTime.now();
    final map = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      if (e.category == ExpenseCategory.income) continue;
      if (e.date.year != now.year || e.date.month != now.month) continue;
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  List<Expense> get recentExpenses =>
      [..._expenses]..sort((a, b) => b.date.compareTo(a.date));

  List<MapEntry<DateTime, double>> get last7DaysSpending {
    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final total = _expenses
          .where((e) => e.category != ExpenseCategory.income &&
              e.date.year == day.year && e.date.month == day.month && e.date.day == day.day)
          .fold<double>(0, (s, e) => s + e.amount);
      result.add(MapEntry(day, total));
    }
    return result;
  }

  // ── Init ──
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();

    // Load theme
    final theme = prefs.getString('themeMode');
    _themeMode = theme == 'light' ? ThemeMode.light : ThemeMode.dark;

    // Load user
    _userName = prefs.getString('userName') ?? 'Alex';
    _monthlyIncome = prefs.getDouble('monthlyIncome') ?? 5000;

    // Load data
    _expenses = _loadList(prefs, 'expenses', Expense.fromJson);
    _budgets  = _loadList(prefs, 'budgets',  Budget.fromJson);
    _goals    = _loadList(prefs, 'goals',    Goal.fromJson);

    if (_expenses.isEmpty) _seedData();

    _isLoading = false;
    notifyListeners();

    // Generate AI insights after data loads
    await _refreshInsights();
    await NotificationService.instance.scheduleReminders();
  }

  List<T> _loadList<T>(SharedPreferences prefs, String key, T Function(Map<String, dynamic>) fromJson) {
    try {
      final raw = prefs.getString(key);
      if (raw == null) return [];
      return (jsonDecode(raw) as List).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('expenses', jsonEncode(_expenses.map((e) => e.toJson()).toList()));
    prefs.setString('budgets',  jsonEncode(_budgets.map((b) => b.toJson()).toList()));
    prefs.setString('goals',    jsonEncode(_goals.map((g) => g.toJson()).toList()));
  }

  // ── Expenses ──
  Future<void> addExpense(Expense e) async {
    _expenses.add(e);
    notifyListeners();
    await _save();
    await _refreshInsights();
  }

  Future<void> updateExpense(Expense e) async {
    final idx = _expenses.indexWhere((x) => x.id == e.id);
    if (idx != -1) { _expenses[idx] = e; notifyListeners(); await _save(); }
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    await _save();
  }

  // ── Budgets ──
  Future<void> addBudget(Budget b) async {
    _budgets.add(b);
    notifyListeners();
    await _save();
  }

  Future<void> updateBudget(Budget b) async {
    final idx = _budgets.indexWhere((x) => x.id == b.id);
    if (idx != -1) { _budgets[idx] = b; notifyListeners(); await _save(); }
  }

  Future<void> deleteBudget(String id) async {
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
    await _save();
  }

  // ── Goals ──
  Future<void> addGoal(Goal g) async {
    _goals.add(g);
    notifyListeners();
    await _save();
  }

  Future<void> addGoalContribution(String goalId, double amount, {String? note}) async {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx == -1) return;
    final goal = _goals[idx];
    final contribution = GoalContribution(amount: amount, date: DateTime.now(), note: note);
    goal.contributions.add(contribution);
    _goals[idx] = goal.copyWith(savedAmount: goal.savedAmount + amount);
    notifyListeners();
    await _save();
    if (_goals[idx].isCompleted) {
      _insights.insert(0, AIInsight(
        type: InsightType.goalAlert,
        severity: InsightSeverity.positive,
        title: '🎉 Goal Achieved!',
        message: 'You\'ve reached your "${goal.name}" goal! Time to set your next milestone.',
        actionLabel: 'Set New Goal',
      ));
      notifyListeners();
    }
  }

  Future<void> updateGoal(Goal g) async {
    final idx = _goals.indexWhere((x) => x.id == g.id);
    if (idx != -1) { _goals[idx] = g; notifyListeners(); await _save(); }
  }

  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
    await _save();
  }

  // ── Insights ──
  Future<void> _refreshInsights() async {
    final newInsights = AIService.generateInsights(
      expenses: _expenses,
      budgets: _budgets,
      goals: _goals,
      monthlyIncome: _monthlyIncome,
    );
    // Keep old read insights, add new ones at top
    final existingIds = _insights.map((i) => i.id).toSet();
    for (final insight in newInsights) {
      if (!existingIds.contains(insight.id)) {
        _insights.insert(0, insight);
      }
    }
    // Cap at 20
    if (_insights.length > 20) _insights = _insights.take(20).toList();
    notifyListeners();
  }

  void markInsightRead(String id) {
    final idx = _insights.indexWhere((i) => i.id == id);
    if (idx != -1) { _insights[idx].isRead = true; notifyListeners(); }
  }

  void markAllInsightsRead() {
    for (final i in _insights) { i.isRead = true; }
    notifyListeners();
  }

  // ── Theme ──
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setString('themeMode', _themeMode.name));
  }

  // ── Settings ──
  Future<void> updateUserName(String name) async {
    _userName = name;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('userName', name);
  }

  Future<void> updateMonthlyIncome(double income) async {
    _monthlyIncome = income;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('monthlyIncome', income);
    await _refreshInsights();
  }

  // ── Seed data ──
  void _seedData() {
    final now = DateTime.now();
    _expenses = [
      Expense(title: 'Salary', amount: 5000, category: ExpenseCategory.income, date: DateTime(now.year, now.month, 1)),
      Expense(title: 'Grocery Run', amount: 87.50, category: ExpenseCategory.food, date: now.subtract(const Duration(days: 1))),
      Expense(title: 'Uber to Work', amount: 12.00, category: ExpenseCategory.transport, date: now.subtract(const Duration(days: 1))),
      Expense(title: 'Netflix', amount: 15.99, category: ExpenseCategory.entertainment, date: now.subtract(const Duration(days: 2)), isRecurring: true),
      Expense(title: 'Electricity Bill', amount: 134.00, category: ExpenseCategory.bills, date: now.subtract(const Duration(days: 3)), isRecurring: true),
      Expense(title: 'Lunch – Thai Place', amount: 22.00, category: ExpenseCategory.food, date: now.subtract(const Duration(days: 3))),
      Expense(title: 'New Sneakers', amount: 89.99, category: ExpenseCategory.shopping, date: now.subtract(const Duration(days: 4))),
      Expense(title: 'Gym Membership', amount: 45.00, category: ExpenseCategory.health, date: now.subtract(const Duration(days: 5)), isRecurring: true),
      Expense(title: 'Coffee & Pastry', amount: 8.50, category: ExpenseCategory.food, date: now.subtract(const Duration(days: 5))),
      Expense(title: 'Movie Night', amount: 28.00, category: ExpenseCategory.entertainment, date: now.subtract(const Duration(days: 6))),
      Expense(title: 'Savings Transfer', amount: 300.00, category: ExpenseCategory.savings, date: now.subtract(const Duration(days: 7))),
      Expense(title: 'Dinner Out', amount: 64.00, category: ExpenseCategory.food, date: now.subtract(const Duration(days: 7))),
      Expense(title: 'Bus Pass', amount: 35.00, category: ExpenseCategory.transport, date: now.subtract(const Duration(days: 8)), isRecurring: true),
      Expense(title: 'Amazon Order', amount: 47.30, category: ExpenseCategory.shopping, date: now.subtract(const Duration(days: 9))),
      Expense(title: 'Doctor Visit', amount: 55.00, category: ExpenseCategory.health, date: now.subtract(const Duration(days: 10))),
    ];

    _budgets = [
      Budget(name: 'Food & Dining', limit: 400, category: ExpenseCategory.food),
      Budget(name: 'Transport', limit: 150, category: ExpenseCategory.transport),
      Budget(name: 'Entertainment', limit: 100, category: ExpenseCategory.entertainment),
      Budget(name: 'Shopping', limit: 200, category: ExpenseCategory.shopping),
      Budget(name: 'Health', limit: 150, category: ExpenseCategory.health),
      Budget(name: 'Bills', limit: 300, category: ExpenseCategory.bills),
    ];

    _goals = [
      Goal(
        name: 'Emergency Fund',
        emoji: '🛡️',
        targetAmount: 10000,
        savedAmount: 3200,
        targetDate: DateTime(now.year + 1, now.month),
        type: GoalType.emergency,
      ),
      Goal(
        name: 'New MacBook',
        emoji: '💻',
        targetAmount: 2500,
        savedAmount: 1100,
        targetDate: DateTime(now.year, now.month + 4),
        type: GoalType.purchase,
      ),
      Goal(
        name: 'Bali Holiday',
        emoji: '🏖️',
        targetAmount: 3000,
        savedAmount: 450,
        targetDate: DateTime(now.year + 1, 6),
        type: GoalType.savings,
      ),
    ];
  }
}
