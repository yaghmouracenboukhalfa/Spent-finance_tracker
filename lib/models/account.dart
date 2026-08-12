import 'user.dart';
import 'transaction.dart';
import 'transaction_manager.dart';
import 'transaction_balance.dart';

class Account {
  final String id;// Unique identifier for the account
  User user;// nome + password(2 strings)
  TransactionManager transactionManager;// manages transactions and balance
  String accountType;// e.g., 'savings', 'checking', etc.

  Account({
    required this.user,
    required this.accountType,
    TransactionBalance? balance,
  })  : id = DateTime.now().microsecondsSinceEpoch.toString(),
        transactionManager =
            TransactionManager(balance: balance ?? TransactionBalance());//id is generated based on the current timestamp 

  void addTransaction(Transaction transaction) {
    transactionManager.addTransaction(transaction);
  }

  double get currentBalance => transactionManager.balance.totalAmount;
  /*double  currentBalance() {
    return transactionManager.balance.totalAmount;
  }*/

  void changeAccountType(String newAccountType) {
    accountType = newAccountType;
  }

  void changePassword(String newPassword) {
    user.changePassword(newPassword);
  }

  void changeName(String newName) {
    user.changeName(newName);
  }

  void resetAccount() {
    transactionManager.clearTransactions();
  }

  bool login(String name, String password) {
    return user.login(name, password);
  }

 // ---- JSON ----
  Map<String, dynamic> toJson() => {
        'id': id,
        'user': user.toJson(),
        'accountType': accountType,
        'transactionManager': transactionManager.toJson(),
      };

  Account.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        user = User.fromJson(json['user']),
        accountType = json['accountType'],
        transactionManager =
            TransactionManager.fromJson(json['transactionManager']);
}
