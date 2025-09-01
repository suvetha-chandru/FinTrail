import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';

final firebaseServiceProvider = Provider((ref) => FirebaseService());

// Helper function to safely convert to double
double _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

// Budget Providers - explicitly set as double
final groceryBudgetProvider = StateProvider<double>((ref) => 0.0); // Changed to 0.0
final lunchBudgetProvider = StateProvider<double>((ref) => 0.0);   // Changed to 0.0
final othersBudgetProvider = StateProvider<double>((ref) => 0.0);  // Changed to 0.0

final budgetInitializerProvider = FutureProvider<void>((ref) async {
  final service = ref.read(firebaseServiceProvider);
  final budgets = await service.getBudgets();
  ref.read(groceryBudgetProvider.notifier).state = _toDouble(budgets['grocery']);
  ref.read(lunchBudgetProvider.notifier).state = _toDouble(budgets['lunch']);
  ref.read(othersBudgetProvider.notifier).state = _toDouble(budgets['others']);
});

// Spending Providers
final grocerySpentProvider = StateNotifierProvider<SpendingNotifier, double>((ref) {
  return SpendingNotifier(0.0, 'grocery', ref);
});

final lunchSpentProvider = StateNotifierProvider<SpendingNotifier, double>((ref) {
  return SpendingNotifier(0.0, 'lunch', ref);
});

final otherSpentProvider = StateNotifierProvider<SpendingNotifier, double>((ref) {
  return SpendingNotifier(0.0, 'others', ref);
});

// Remaining Budget Provider
final remainingBudgetsProvider = StateNotifierProvider<RemainingBudgetNotifier, Map<String, double>>((ref) {
  return RemainingBudgetNotifier(ref);
});

class SpendingNotifier extends StateNotifier<double> {
  final String category;
  final Ref ref;
  
  SpendingNotifier(super.state, this.category, this.ref) {
    _initialize();
  }

  Future<void> _initialize() async {
    final totals = await ref.read(firebaseServiceProvider).getSpendingTotals();
    state = _toDouble(totals[category]); // Added conversion
  }

  void add(double amount) {
    state += amount;
    _saveToFirestore();
    _updateRemainingBudget();
  }

  void reset(double value) {
    state = value;
    _saveToFirestore();
    _updateRemainingBudget();
  }

  Future<void> _saveToFirestore() async {
    try {
      await FirebaseFirestore.instance
          .collection('spendingTotals')
          .doc('current')
          .set({
            category: state,
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error saving spending totals: $e');
    }
  }

  void _updateRemainingBudget() {
    final budget = ref.read(
      category == 'grocery' ? groceryBudgetProvider :
      category == 'lunch' ? lunchBudgetProvider :
      othersBudgetProvider
    );
    ref.read(remainingBudgetsProvider.notifier).updateRemaining(
      category, 
      _toDouble(budget) - state // Added conversion
    );
  }
}

class RemainingBudgetNotifier extends StateNotifier<Map<String, double>> {
  final Ref ref;
  
  RemainingBudgetNotifier(this.ref) : super({'grocery': 0.0, 'lunch': 0.0, 'others': 0.0}) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('remainingBudgets')
          .doc('current')
          .get();

      if (doc.exists) {
        state = {
          'grocery': _toDouble(doc.data()?['grocery']), // Added conversion
          'lunch': _toDouble(doc.data()?['lunch']),     // Added conversion
          'others': _toDouble(doc.data()?['others']),   // Added conversion
        };
      }
    } catch (e) {
      debugPrint('Error initializing remaining budgets: $e');
    }
  }

  Future<void> updateRemaining(String category, double value) async {
    state = {...state, category: value};
    
    try {
      await FirebaseFirestore.instance
          .collection('remainingBudgets')
          .doc('current')
          .set({
            category: value,
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating remaining budget: $e');
    }
  }
}