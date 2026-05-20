import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart'
    as sb;

import '../../../services/database/supabase_service.dart';
import '../../../services/cache/hive_service.dart';
import '../models/expense.dart';

class ExpenseRepository {
  sb.SupabaseClient get _client =>
      SupabaseService.client;

  Future<List<Expense>> getExpenses() async {
    try {
      final user =
          SupabaseService.currentUser;

      if (user == null) {
        throw Exception(
          "User session unavailable.",
        );
      }

      final response = await _client
          .from('expenses')
          .select()
          .eq('user_id', user.id)
          .order(
            'created_at',
            ascending: false,
          );

      final List<dynamic> list =
          response as List<dynamic>;

      final expenses = list
          .map(
            (e) => Expense.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList();

      final cacheData = expenses
          .map((e) => e.toJson())
          .toList();

      await HiveService.saveExpenses(
        cacheData,
      );

      return expenses;
    } catch (e) {
      final List<Map<String, dynamic>>
          cached =
          HiveService.getExpenses();

      return cached
          .map(
            (e) => Expense.fromJson(e),
          )
          .toList();
    }
  }

  Future<Expense> createExpense(
    Expense expense,
  ) async {
    try {
      final response = await _client
          .from('expenses')
          .insert(expense.toJson())
          .select()
          .single();

      final created =
          Expense.fromJson(response);

      final List<Expense> current =
          await getExpenses();

      current.insert(0, created);

      await HiveService.saveExpenses(
        current
            .map((e) => e.toJson())
            .toList(),
      );

      return created;
    } catch (e) {
      final List<Expense> current =
          await getExpenses();

      current.insert(0, expense);

      await HiveService.saveExpenses(
        current
            .map((e) => e.toJson())
            .toList(),
      );

      await HiveService.queuePendingSync(
        'add_expense',
        expense.toJson(),
      );

      return expense;
    }
  }

  Future<void> deleteExpense(
    String expenseId,
  ) async {
    try {
      await _client
          .from('expenses')
          .delete()
          .eq('id', expenseId);

      final List<Expense> current =
          await getExpenses();

      current.removeWhere(
        (e) => e.id == expenseId,
      );

      await HiveService.saveExpenses(
        current
            .map((e) => e.toJson())
            .toList(),
      );
    } catch (e) {
      final List<Expense> current =
          await getExpenses();

      current.removeWhere(
        (e) => e.id == expenseId,
      );

      await HiveService.saveExpenses(
        current
            .map((e) => e.toJson())
            .toList(),
      );

      await HiveService.queuePendingSync(
        'delete_expense',
        {'id': expenseId},
      );
    }
  }

  Future<void>
      syncOfflinePendingChanges() async {
    final queue =
        HiveService.getPendingSyncQueue();

    if (queue.isEmpty) {
      return;
    }

    for (final item in queue) {
      final String action =
          item['action'];

      final Map<String, dynamic>
          payload =
          Map<String, dynamic>.from(
        item['payload'],
      );

      try {
        if (action == 'add_expense') {
          await _client
              .from('expenses')
              .insert(payload);
        } else if (action ==
            'delete_expense') {
          await _client
              .from('expenses')
              .delete()
              .eq('id', payload['id']);
        }
      } catch (e) {
        return;
      }
    }

    await HiveService
        .clearPendingSyncQueue();
  }
}