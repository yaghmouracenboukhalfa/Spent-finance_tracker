import 'account.dart';
import 'transaction.dart';

class Accounts {
  List<Account> accountsList = [];

  Accounts();

  void addAccount(Account account) {
    accountsList.add(account);
  }

  bool deleteAccount(String id) {
    int i = accountsList.indexWhere((a) => a.id == id);// i= index of the account with the given id
    if (i == -1) {
      print('Account not found');
      return false;
    }
    accountsList.removeAt(i);
    return true;
  }

  void deleteAllAccounts() {
    accountsList.clear();
  }

  void transferMoney(Account fromAccount, Account toAccount, double amount) {
    if (fromAccount.currentBalance < amount) {
      print('Insufficient funds');
      return;
    }
    Transaction expense = Transaction(
      title: 'Transfer to ${toAccount.accountType}',
      isIncome: false,
      amount: amount,
      date: DateTime.now(),
      category: 'Transfer',
    );
    Transaction income = Transaction(
      title: 'Transfer from ${fromAccount.accountType}',
      isIncome: true,
      amount: amount,
      date: DateTime.now(),
      category: 'Transfer',
    );
    fromAccount.addTransaction(expense);
    toAccount.addTransaction(income);
  }

  double totalBalance() {
    double total = 0.0;
    for (Account account in accountsList) {
      total += account.currentBalance;
    }
    print('Total balance: \$${total.toStringAsFixed(2)}');
    return total;
  }

  double totalExpense() {
    double total = 0.0;
    for (Account account in accountsList) {
      total += account.transactionManager.balance.totalExpense;
    }
    print('Total expense: \$${total.toStringAsFixed(2)}');
    return total;
  }

  double totalIncome() {
    double total = 0.0;
    for (Account account in accountsList) {
      total += account.transactionManager.balance.totalIncome;
    }
    print('Total income: \$${total.toStringAsFixed(2)}');
    return total;
  }
// ---- JSON ----
  Map<String, dynamic> toJson() => {
        'accountsList': accountsList.map((a) => a.toJson()).toList(),
      };

  factory Accounts.fromJson(Map<String, dynamic> json) {
    Accounts accounts = Accounts();
    accounts.accountsList =
        (json['accountsList'] as List).map((a) => Account.fromJson(a)).toList();
    return accounts;
  }
}
