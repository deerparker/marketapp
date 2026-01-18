import '../banking_provider.dart';

abstract class BankService {
  Future<Account> getAccount();
  Future<List<Transaction>> getTransactions();
}

class StubBankService implements BankService {
  @override
  Future<Account> getAccount() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Account(
      id: '1',
      name: 'Main Checking',
      balance: 12450.75,
      accountNumber: '**** 4512',
    );
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Transaction(
        id: '1',
        title: 'Apple Store',
        subtitle: 'Electronics',
        amount: 99.99,
        date: DateTime.now().subtract(const Duration(hours: 2)),
        isDebit: true,
      ),
      Transaction(
        id: '2',
        title: 'Salary Deposit',
        subtitle: 'Employer Inc.',
        amount: 4500.00,
        date: DateTime.now().subtract(const Duration(days: 1)),
        isDebit: false,
      ),
      Transaction(
        id: '3',
        title: 'Starbucks',
        subtitle: 'Coffee',
        amount: 5.45,
        date: DateTime.now().subtract(const Duration(days: 2)),
        isDebit: true,
      ),
      Transaction(
        id: '4',
        title: 'Netflix',
        subtitle: 'Subscription',
        amount: 15.99,
        date: DateTime.now().subtract(const Duration(days: 3)),
        isDebit: true,
      ),
      Transaction(
        id: '5',
        title: 'Uber',
        subtitle: 'Transport',
        amount: 24.50,
        date: DateTime.now().subtract(const Duration(days: 4)),
        isDebit: true,
      ),
    ];
  }
}

class RemoteBankService implements BankService {
  @override
  Future<Account> getAccount() async {
    // TODO: Implement API call
    throw UnimplementedError();
  }

  @override
  Future<List<Transaction>> getTransactions() async {
    // TODO: Implement API call
    throw UnimplementedError();
  }
}
