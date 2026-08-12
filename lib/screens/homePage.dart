import 'dart:math';
import 'package:flutter/material.dart';
import '../models/quotes.dart';
import '../services/storage_service.dart';
import 'transaction_page.dart';
import 'dashboard_page.dart';
import 'budgeting_page.dart';
import 'account_page.dart';


class HomePage extends StatefulWidget {
  final AppData appData;

  const HomePage({super.key, required this.appData});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Quote> quotes = [q1, q2, q3, q4, q5, q6, q7, q8, q9, q10, q11, q12, q13, q14];
  late int selectedQuoteIndex;

  @override
  void initState() {
    super.initState();
    selectedQuoteIndex = Random().nextInt(quotes.length);
  }

  // ─────────────────────────────
  // DATA HELPERS — computed from widget.appData
  // ─────────────────────────────

  double get _totalBalance {
    double total = 0;
    for (var account in widget.appData.accounts.accountsList) {
      total += account.currentBalance;
    }
    return total;
  }

  double get _totalIncome {
    double total = 0;
    for (var account in widget.appData.accounts.accountsList) {
      total += account.transactionManager.balance.totalIncome;
    }
    return total;
  }

  double get _totalExpense {
    double total = 0;
    for (var account in widget.appData.accounts.accountsList) {
      total += account.transactionManager.balance.totalExpense;
    }
    return total;
  }

  DateTime get _monthStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  double get _monthlyIncome {
    double total = 0;
    for (var account in widget.appData.accounts.accountsList) {
      final txs = account.transactionManager
          .filterByDate(_monthStart, DateTime.now())
          .where((t) => t.isIncome);
      for (var t in txs) {
        total += t.amount;
      }
    }
    return total;
  }

  double get _monthlyExpense {
    double total = 0;
    for (var account in widget.appData.accounts.accountsList) {
      final txs = account.transactionManager
          .filterByDate(_monthStart, DateTime.now())
          .where((t) => !t.isIncome);
      for (var t in txs) {
        total += t.amount;
      }
    }
    return total;
  }

  double get _savedThisMonth => _monthlyIncome - _monthlyExpense;

  double get _budgetUsagePercent {
    final budget = widget.appData.budgeting.budgetAmount;
    if (budget == 0) return 0;
    return (widget.appData.budgeting.spentAmount / budget) * 100;
  }

  String _money(double amount) => '${amount.toStringAsFixed(2)} DZD';

  @override
  Widget build(BuildContext context) {
    final monthlyChange = _monthlyIncome - _monthlyExpense;
    final changeSign = monthlyChange >= 0 ? '+' : '-';

    return Scaffold(

      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background2.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              Text(
                _formatDate(DateTime.now()),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 24),

              // MOTIVATION CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 255, 255, 255),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Image(
                        image: AssetImage('assets/images/finance_buddy.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Your Finance Buddy says",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            quotes[selectedQuoteIndex].text,
                            style: const TextStyle(
                              color: Color(0xFF171A21),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // NET WORTH CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2864E8), Color(0xFF174ED1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2864E8).withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "Balance",
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _money(_totalBalance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$changeSign${_money(monthlyChange.abs())} this month',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                _money(_totalIncome),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Total income",
                                style: TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Container(height: 40, width: 1, color: Colors.white24),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                _money(_totalExpense),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Total expenses",
                                style: TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "Quick Actions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _quickAction(
                    icon: Icons.remove,
                    label: "Expense",
                    color: Colors.red,
                    onTap: () async {
                     await Navigator.push(
                     context,
                     MaterialPageRoute(builder: (context) => TransactionPage(appData: widget.appData)),
                     );
                     setState(() {});
                    },
                  ),
                  _quickAction(
                    icon: Icons.add,
                    label: "Income",
                    color: Colors.blue,
                  onTap: () async {
                    await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TransactionPage(appData: widget.appData)),
                  );
                     setState(() {});
                  },
                  ),
                  _quickAction(
                    icon: Icons.dashboard,
                    label: "Dashboard",
                    color: Colors.green,
                    
                    onTap: () async {//change  later to dashboard page
                      await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DashboardPage(appData: widget.appData)),
                   );
                     setState(() {});
                  },
                  ),
                  _quickAction(
                    icon: Icons.savings,
                    label: "Budget",
                    color: Colors.orange,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => BudgetingPage(appData: widget.appData)),
                      );
                      setState(() {});
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                "This Month",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      icon: Icons.trending_up,
                      iconColor: Colors.green,
                      value: _money(_monthlyIncome),
                      title: "Monthly Income",
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _statCard(
                      icon: Icons.trending_down,
                      iconColor: Colors.red,
                      value: _money(_monthlyExpense),
                      title: "Monthly Expenses",
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      icon: Icons.savings_outlined,
                      iconColor: Colors.blue,
                      value: _money(_savedThisMonth),
                      title: "Saved This Month",
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _statCard(
                      icon: Icons.percent,
                      iconColor: Colors.deepPurple,
                      value: '${_budgetUsagePercent.toStringAsFixed(0)}%',
                      title: "Budget Usage",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: 0,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF2864E8),
          unselectedItemColor: Colors.grey,
          elevation: 0,
          onTap: (index) async {
            if (index == 1) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TransactionPage(appData: widget.appData)),
              );
              setState(() {});
            }
            // Navigate directly to BudgetingPage when tapping the Budget tab
            if (index == 2) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BudgetingPage(appData: widget.appData)),
              );
              setState(() {});
            }
            if (index == 3) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DashboardPage(appData: widget.appData)),
              );
              setState(() {});
            }
            if (index == 4) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AccountPage(appData: widget.appData)),
              );
              setState(() {});
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), activeIcon: Icon(Icons.swap_horiz), label: "Transactions"),
            BottomNavigationBarItem(icon: Icon(Icons.savings), activeIcon: Icon(Icons.savings), label: "Budget"),
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), activeIcon: Icon(Icons.dashboard), label: "Dashboard"),
            BottomNavigationBarItem(icon: Icon(Icons.person), activeIcon: Icon(Icons.person), label: "Account"),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────
  // QUICK ACTION WIDGET (fixed: only ONE tappable icon button + plain text label)
  // ─────────────────────────────

  Widget _quickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 80,
      child: Column(
        children: [
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(14),
              backgroundColor: color.withValues(alpha: 0.12),
              elevation: 0,
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────
  // STAT CARD WIDGET
  // ─────────────────────────────

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String title,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const Icon(Icons.more_horiz, color: Colors.grey, size: 20),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final List<String> months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final List<String> days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}