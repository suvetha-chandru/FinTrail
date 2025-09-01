import 'package:expense_tracker_client1/provider/budget_provider.dart' as budget_providers;
import 'package:expense_tracker_client1/provider/daily_expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:expense_tracker_client1/widgets/daily_entry_table.dart';

class Homescreen extends ConsumerWidget {
  const Homescreen({super.key});

  // Helper function to safely convert to double
  double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return 0.0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budget_providers.budgetInitializerProvider);
    final dailyEntriesAsync = ref.watch(dailyEntriesProvider);

    return Scaffold(
      body: budgetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (_) {
          return dailyEntriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
            data: (allEntries) {
              final last20Entries = allEntries.length > 20
                  ? allEntries.sublist(0, 20)
                  : allEntries;
              return Container(
                height: double.infinity,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 18, 14, 24),
                      Color.fromARGB(255, 18, 14, 24),
                    ],
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildBudgetTile(ref, 'Grocery', 'grocery'),
                      _buildBudgetTile(ref, 'Lunch', 'lunch'),
                      _buildBudgetTile(ref, 'Others', 'others'),
                      _buildTotalBudgetTile(ref),
                      const SizedBox(height: 20),
                      if (last20Entries.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Recent Expenses',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DailyEntryTable(dailyEntries: last20Entries),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBudgetTile(WidgetRef ref, String label, String category) {
    final budget = _toDouble(ref.watch(
      category == 'grocery' ? budget_providers.groceryBudgetProvider :
      category == 'lunch' ? budget_providers.lunchBudgetProvider :
      budget_providers.othersBudgetProvider
    ));
    
    final spent = _toDouble(ref.watch(
      category == 'grocery' ? budget_providers.grocerySpentProvider :
      category == 'lunch' ? budget_providers.lunchSpentProvider :
      budget_providers.otherSpentProvider
    ));
    
    final remaining = _toDouble(ref.watch(budget_providers.remainingBudgetsProvider)[category] ?? 0.0);

    return Card(
      color: const Color.fromARGB(255, 28, 24, 34),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Budget: ₹${budget.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Spent: ₹${spent.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 239, 193, 53),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Remaining: ₹${remaining.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: remaining < 0 ? Colors.red : Colors.green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalBudgetTile(WidgetRef ref) {
    final groceryBudget = _toDouble(ref.watch(budget_providers.groceryBudgetProvider));
    final lunchBudget = _toDouble(ref.watch(budget_providers.lunchBudgetProvider));
    final othersBudget = _toDouble(ref.watch(budget_providers.othersBudgetProvider));
    final totalBudget = groceryBudget + lunchBudget + othersBudget;

    final grocerySpent = _toDouble(ref.watch(budget_providers.grocerySpentProvider));
    final lunchSpent = _toDouble(ref.watch(budget_providers.lunchSpentProvider));
    final othersSpent = _toDouble(ref.watch(budget_providers.otherSpentProvider));
    final totalSpent = grocerySpent + lunchSpent + othersSpent;

    final remaining = totalBudget - totalSpent;

    return Card(
      color: const Color.fromARGB(255, 28, 24, 34),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Expense',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Budget: ₹${totalBudget.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Spent: ₹${totalSpent.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 239, 193, 53),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Remaining: ₹${remaining.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: remaining < 0 ? Colors.red : Colors.green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}