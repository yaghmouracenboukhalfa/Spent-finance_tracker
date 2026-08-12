import 'transaction.dart';
import 'transaction_balance.dart';

class TransactionManager {
  List<Transaction> transactionsList = [];
  final TransactionBalance balance;//(double totalAmount, double totalIncome, double totalExpense)

  TransactionManager({required this.balance});

  void addTransaction(Transaction transaction) {
    transactionsList.add(transaction);
    if (transaction.isIncome) {
      balance.addIncome(transaction.amount);
    } else {
      balance.addExpense(transaction.amount);
    }
  }

  bool deleteTransaction(String id) {
    int i = transactionsList.indexWhere((t) => t.id == id);
    if (i == -1) {
      print('Transaction not found');
      return false;
    }
    Transaction removed = transactionsList[i];
    // reverse the effect it had on the balance
    if (removed.isIncome) {
      balance.removeIncome(removed.amount);
    } else {
      balance.removeExpense(removed.amount);
    }
    transactionsList.removeAt(i);
    return true;
  }

  int findIndexOfTransaction(String id) {
    return transactionsList.indexWhere((t) => t.id == id);
  }

  void clearTransactions() {
    transactionsList.clear();
    balance.reset();
  }

  List<Transaction> filterByDate(DateTime startDate, DateTime endDate) {
    return transactionsList
        .where((t) => !t.date.isBefore(startDate) && !t.date.isAfter(endDate))
        .toList();
  }

  List<Transaction> filterByCategory(String categoryName) {
    return transactionsList.where((t) => t.category == categoryName).toList();
  }

  List<Transaction> filterByType(bool isIncome) {
    return transactionsList.where((t) => t.isIncome == isIncome).toList();
  }
  // ---- JSON ----
  Map<String, dynamic> toJson() => {
        'transactionsList': transactionsList.map((t) => t.toJson()).toList(),
        'balance': balance.toJson(),
      };

  factory TransactionManager.fromJson(Map<String, dynamic> json) {
    TransactionManager manager = TransactionManager(
      balance: TransactionBalance.fromJson(json['balance']),
    );
    manager.transactionsList = (json['transactionsList'] as List)
        .map((t) => Transaction.fromJson(t))
        .toList();
    return manager;
  }
}