import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import 'dashboard_page.dart';
import '../models/avatars.dart';

class TransactionPage extends StatefulWidget {
  final AppData appData;

  const TransactionPage({super.key, required this.appData});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  String _transactionType = 'Expense';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _transferController = TextEditingController();
  final StorageService _storage = StorageService();
  late ScrollController _scrollController;
  bool _showAppBar = true;

  String? _errorMessage;

  String _name() => widget.appData.user.name;

  Account? get _firstAccount =>
      widget.appData.accounts.accountsList.isNotEmpty
          ? widget.appData.accounts.accountsList[0]
          : null;

  String _accountType() => _firstAccount?.accountType ?? 'No account yet';
  String _accountId() => _firstAccount?.id ?? '—';

  String _money(double amount) => '${amount.toStringAsFixed(2)} DZD';

  double get _availableBalance {
    double total = 0;
    for (var account in widget.appData.accounts.accountsList) {
      total += account.currentBalance;
    }
    return total;
  }

  // Combine every account's transactions into one list, newest first
  List<Transaction> get _allTransactions {
    List<Transaction> all = [];
    for (var account in widget.appData.accounts.accountsList) {
      all.addAll(account.transactionManager.transactionsList);
    }
    all.sort((a, b) => b.date.compareTo(a.date));
    return all;
  }

  Account? _accountOwning(String transactionId) {
    for (var account in widget.appData.accounts.accountsList) {
      if (account.transactionManager.findIndexOfTransaction(transactionId) !=
          -1) {
        return account;
      }
    }
    return null;
  }

  Future<bool> _confirmDelete(Transaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text(
            'Are you sure you want to delete "${transaction.title}" (${_money(transaction.amount)})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _deleteTransaction(Transaction transaction) async {
    final account = _accountOwning(transaction.id);
    if (account == null) return;

    account.transactionManager.deleteTransaction(transaction.id);

    if (!transaction.isIncome) {
      widget.appData.budgeting.removeExpense(transaction.amount);
    }

    await _storage.save(widget.appData);
    setState(() {});
  }

  Future<void> _addTransaction() async {
    setState(() => _errorMessage = null);

    final account = _firstAccount;
    if (account == null) {
      setState(() => _errorMessage = 'Create an account first.');
      return;
    }

    final text = _amountController.text.trim();
    final amount = double.tryParse(text);
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Enter a valid amount.');
      return;
    }

    final isIncome = _transactionType == 'Income';

    Transaction newTransaction = Transaction(
      title: isIncome ? 'Income' : 'Expense',
      isIncome: isIncome,
      amount: amount,
      date: DateTime.now(),
      category: isIncome ? 'Income' : 'Other',
    );

    account.addTransaction(newTransaction);

    // Only expenses count against the budget
    if (!isIncome) {
      widget.appData.budgeting.addExpense(amount);
    }

    await _storage.save(widget.appData);

    _amountController.clear();
    setState(() {}); // refresh balance + list
  }

  /* Future<void> _transferMoney() async {
    setState(() => _errorMessage = null);

    final accounts = widget.appData.accounts.accountsList;
    if (accounts.length < 2) {
      setState(() => _errorMessage =
          'You need at least 2 accounts to transfer between them.');
      return;
    }

    final text = _transferController.text.trim();
    final amount = double.tryParse(text);
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = 'Enter a valid transfer amount.');
      return;
    }

    // NOTE: this always transfers from accounts[0] to accounts[1].
    // Once you build an "select destination account" screen, replace
    // accounts[1] with whatever account the user picks there.
    widget.appData.accounts.transferMoney(accounts[0], accounts[1], amount);
    await _storage.save(widget.appData);

    _transferController.clear();
    setState(() {});
  }*/

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      final show = _scrollController.offset <= 50;
      if (show != _showAppBar) {
        setState(() {
          _showAppBar = show;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transferController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recentTransactions = _allTransactions.take(5).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 250),
          offset: _showAppBar ? Offset.zero : const Offset(0, -1),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: _showAppBar ? 1.0 : 0.0,
            child: AppBar(
              iconTheme: const IconThemeData(color: Colors.white),
              backgroundColor: Colors.transparent,
              elevation: 0,
              surfaceTintColor: Colors.white,
              title: const Text(
                'Transactions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background2.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(22, 25, 22, 280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PROFILE HEADER
              const SizedBox(height: 60),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(width: 20),
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(alpha: 0.12),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                   child: CircleAvatar(
                      backgroundColor: const Color(0xFFE8ECF3),
                      child: Icon(
                      avatarIconFor(widget.appData.user.avatarIndex),
                      size: 40,
                      color: const Color(0xFF667085),
                   ),
                   ),
                  ),
                  const SizedBox(width: 18),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name(),
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${_accountType()} - ${_accountId()}",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color.fromARGB(171, 255, 254, 254),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 45),

              // BALANCE
              const Text(
                "Available Balance",
                style: TextStyle(
                  fontSize: 18,
                  color: Color.fromARGB(185, 255, 255, 255),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _money(_availableBalance),
                style: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1.5,
                  color: Color(0xFF101828),
                ),
              ),

              const SizedBox(height: 20),

              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),

              // ADD TRANSACTION CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _inputBox(
                        hint: "Enter amount",
                        icon: Icons.attach_money,
                        controller: _amountController,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFD),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFD9E2F0)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _transactionType,
                            items: const [
                              DropdownMenuItem(
                                value: 'Expense',
                                child: Text('Cost',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF344054),
                                    )),
                              ),
                              DropdownMenuItem(
                                value: 'Income',
                                child: Text('Gain',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF344054),
                                    )),
                              ),
                            ],
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 20,
                              color: Color(0xFF667085),
                            ),
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() {
                                _transactionType = val;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          onPressed: _addTransaction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2875EA),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            "Add",
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              const SizedBox(height: 38),

              // TRANSACTION HISTORY HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Transaction History",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF101828),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DashboardPage(appData: widget.appData),
                        ),
                      );
                    },
                    child: const Row(
                      children: [
                        Text(
                          " see all",
                          style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF2875EA),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(Icons.chevron_right, color: Color(0xFF2875EA)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // TRANSACTION LIST (real data)
              // Swipe left on a row to delete it (with confirmation).
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: recentTransactions.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No transactions yet.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : Column(
                        children: [
                          for (int i = 0; i < recentTransactions.length; i++) ...[
                            Dismissible(
                              key: ValueKey(recentTransactions[i].id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF3D4F),
                                  borderRadius: i == 0
                                      ? const BorderRadius.vertical(
                                          top: Radius.circular(22))
                                      : (i == recentTransactions.length - 1
                                          ? const BorderRadius.vertical(
                                              bottom: Radius.circular(22))
                                          : BorderRadius.zero),
                                ),
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              confirmDismiss: (_) =>
                                  _confirmDelete(recentTransactions[i]),
                              onDismissed: (_) =>
                                  _deleteTransaction(recentTransactions[i]),
                              child: _transaction(
                                icon: recentTransactions[i].isIncome
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                iconColor: recentTransactions[i].isIncome
                                    ? const Color(0xFF20B979)
                                    : const Color(0xFFFF3D4F),
                                iconBackground: recentTransactions[i].isIncome
                                    ? const Color(0xFFE7F9F1)
                                    : const Color(0xFFFFECEF),
                                title: recentTransactions[i].title,
                                date: _formatDate(recentTransactions[i].date),
                                amount:
                                    '${recentTransactions[i].isIncome ? '+' : '-'}${_money(recentTransactions[i].amount)}',
                                type: recentTransactions[i].isIncome
                                    ? 'Income'
                                    : 'Expense',
                                amountColor: recentTransactions[i].isIncome
                                    ? const Color(0xFF16A66A)
                                    : const Color(0xFFEF233C),
                                onDelete: () =>
                                    _deleteTransaction(recentTransactions[i]),
                              ),
                            ),
                            if (i != recentTransactions.length - 1) _divider(),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
    final time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return isToday ? 'Today, $time' : '${date.day}/${date.month}/${date.year}, $time';
  }

  Widget _inputBox({
    required String hint,
    required IconData icon,
    TextEditingController? controller,
  }) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFD9E2F0)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF98A2B3)),
          hintStyle: const TextStyle(color: Color(0xFF98A2B3), fontSize: 14),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        ),
      ),
    );
  }

  Widget _transaction({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    required String date,
    required String amount,
    required String type,
    required Color amountColor,
    VoidCallback? onDelete,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF101828),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  date,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF98A2B3)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                type,
                style: const TextStyle(fontSize: 12, color: Color(0xFF98A2B3)),
              ),
            ],
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline,
                  size: 20, color: Color(0xFF98A2B3)),
              tooltip: 'Delete transaction',
              splashRadius: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, color: Color(0xFFEEF2F6)),
    );
  }
}