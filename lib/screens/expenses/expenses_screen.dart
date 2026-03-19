import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'add_expense_sheet.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _search = '';
  ExpenseCategory? _filterCat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Consumer<AppProvider>(builder: (context, provider, _) {
        var all = provider.recentExpenses;
        if (_filterCat != null) all = all.where((e) => e.category == _filterCat).toList();
        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          all = all.where((e) => e.title.toLowerCase().contains(q) || e.category.label.toLowerCase().contains(q)).toList();
        }

        // Group by date
        final grouped = groupBy(all, (e) => DateFormat('yyyy-MM-dd').format(e.date));

        return Column(
          children: [
            // Search + filter bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search transactions…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () => setState(() => _search = ''))
                      : null,
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            const SizedBox(height: 10),
            // Category filter chips
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _FilterChip(label: 'All', selected: _filterCat == null, onTap: () => setState(() => _filterCat = null)),
                  ...ExpenseCategory.values.map((c) => _FilterChip(
                    label: c.label,
                    selected: _filterCat == c,
                    color: c.color,
                    onTap: () => setState(() => _filterCat = _filterCat == c ? null : c),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 4),

            Expanded(
              child: all.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long_rounded,
                      title: 'No Transactions',
                      subtitle: _search.isNotEmpty ? 'No results for "$_search"' : 'No transactions in this category',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: grouped.length,
                      itemBuilder: (_, i) {
                        final dateKey = grouped.keys.elementAt(i);
                        final items   = grouped[dateKey]!;
                        final date    = DateTime.parse(dateKey);
                        final dayTotal = items.where((e) => e.category != ExpenseCategory.income).fold<double>(0, (s, e) => s + e.amount);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDate(date), style: Theme.of(context).textTheme.titleSmall),
                                  Text('-${fmtCurrency(dayTotal)}', style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                            ),
                            ...items.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Dismissible(
                                key: Key(e.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)),
                                  child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                                ),
                                confirmDismiss: (_) async => await _confirmDelete(context),
                                onDismissed: (_) => provider.deleteExpense(e.id),
                                child: ExpenseTile(
                                  expense: e,
                                  onTap: () => showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => AddExpenseSheet(existing: e),
                                  ),
                                ),
                              ),
                            )),
                          ],
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) return 'Today';
    if (d.year == now.year && d.month == now.month && d.day == now.day - 1) return 'Yesterday';
    return DateFormat('EEEE, MMM d').format(d);
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    ) ?? false;
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c : c.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : c,
          ),
        ),
      ),
    );
  }
}
