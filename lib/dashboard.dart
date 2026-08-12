import 'models/user.dart';
import 'models/accounts.dart';
import 'services/budgeting.dart';

class Dashboard {
  User user;
  Accounts accounts;
  Budgeting budgeting;

  Dashboard({required this.user, required this.accounts, required this.budgeting});

  void showDashboard() {
    accounts.totalBalance();
    accounts.totalIncome();
    accounts.totalExpense();
    budgeting.progressReport();
  }
}
