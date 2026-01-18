import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/service_locator.dart';

class Transaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final DateTime date;
  final bool isDebit;

  Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.isDebit,
  });
}

class Account {
  final String id;
  final String name;
  final double balance;
  final String accountNumber;

  Account({
    required this.id,
    required this.name,
    required this.balance,
    required this.accountNumber,
  });
}

final accountProvider = FutureProvider<Account>((ref) async {
  final service = ref.watch(bankServiceProvider);
  return service.getAccount();
});

final transactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final service = ref.watch(bankServiceProvider);
  return service.getTransactions();
});
