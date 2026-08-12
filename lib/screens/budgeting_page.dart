import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/budgeting.dart';

class BudgetingPage extends StatefulWidget {
  final AppData appData;

  const BudgetingPage({super.key, required this.appData});

  @override
  State<BudgetingPage> createState() => _BudgetingPageState();
}

class _BudgetingPageState extends State<BudgetingPage> {
  final StorageService _storage = StorageService();
  final TextEditingController _amountController = TextEditingController();

  Budgeting get _budget => widget.appData.budgeting;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveBudgetAmount(double amount) async {
    _budget.setBudget(amount);
    await _storage.save(widget.appData);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Budget',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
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
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              _buildOverview(),
              const SizedBox(height: 28),
              const Text(
                'Current period',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Color.fromARGB(255, 255, 255, 255),
                ),
              ),
              const SizedBox(height: 14),
              _buildBudgetCard(),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildAddBudgetButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // ===========================================================================
  // OVERVIEW
  // ===========================================================================

  Widget _buildOverview() {
    final remaining = _budget.getRemainingBudget();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total budget',
                style: TextStyle(
                  color: Color(0xFFB8BDC7),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        size: 14, color: Color(0xFFE7E9ED)),
                    SizedBox(width: 5),
                    Text(
                      'Overview',
                      style: TextStyle(
                        color: Color(0xFFE7E9ED),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '\$${_budget.budgetAmount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _overviewItem(
                  title: 'Spent',
                  value: '\$${_budget.spentAmount.toStringAsFixed(2)}',
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
              Container(width: 1, height: 38, color: Colors.white.withValues(alpha: 0.12)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: _overviewItem(
                    title: 'Remaining',
                    value: '\$${remaining.toStringAsFixed(2)}',
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewItem({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 17, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF979DA8),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // BUDGET CARD (single card, driven by the real Budgeting model)
  // ===========================================================================

  Widget _buildBudgetCard() {
    final double percentage = _budget.budgetAmount <= 0
        ? 0
        : (_budget.spentAmount / _budget.budgetAmount).clamp(0.0, 1.0);

    final double remaining = _budget.getRemainingBudget();
    final bool completed = _budget.spentAmount >= _budget.budgetAmount && _budget.budgetAmount > 0;
    final bool exceeded = _budget.spentAmount > _budget.budgetAmount;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9EBF0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _getBudgetColor(percentage).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  completed
                      ? Icons.check_circle_outline_rounded
                      : Icons.account_balance_wallet_outlined,
                  color: _getBudgetColor(percentage),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Budget',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1B1E24),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Personal spending',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9297A2),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz_rounded, color: Color(0xFF858A94)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showEditBudgetSheet();
                  } else if (value == 'reset') {
                    _resetBudget();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'reset',
                    child: Row(
                      children: [
                        Icon(Icons.refresh_rounded, size: 18),
                        SizedBox(width: 10),
                        Text('Reset'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${_budget.spentAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF171A21),
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(width: 7),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'of \$${_budget.budgetAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9297A2),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${(percentage * 100).round()}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _getBudgetColor(percentage),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 9,
              backgroundColor: const Color(0xFFF0F1F4),
              valueColor: AlwaysStoppedAnimation<Color>(_getBudgetColor(percentage)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _getBudgetColor(percentage),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      exceeded
                          ? 'Over budget'
                          : completed
                              ? 'Budget completed'
                              : '\$${remaining.toStringAsFixed(2)} left',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: exceeded ? const Color(0xFFD84B4B) : const Color(0xFF6F7580),
                      ),
                    ),
                  ],
                ),
              ),
              _buildDateRange(_budget.startDate, _budget.endDate),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateRange(DateTime start, DateTime end) {
    return Row(
      children: [
        const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF9A9FA8)),
        const SizedBox(width: 5),
        Text(
          '${_formatDate(start)} - ${_formatDate(end)}',
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF8C929D),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _resetBudget() async {
    _budget.reset();
    await _storage.save(widget.appData);
    setState(() {});
  }

  // ===========================================================================
  // ADD/EDIT BUDGET BUTTON + SHEET (now wired to the real model)
  // ===========================================================================

  Widget _buildAddBudgetButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: _showEditBudgetSheet,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3B82F6),
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.black.withValues(alpha: 0.20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.edit_outlined, size: 22),
            const SizedBox(width: 8),
            Text(
              _budget.budgetAmount > 0 ? 'Edit Budget' : 'Set Budget',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBudgetSheet() {
    _amountController.text =
        _budget.budgetAmount > 0 ? _budget.budgetAmount.toStringAsFixed(2) : '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            left: 22,
            right: 22,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 25,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCDDE2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Set Your Budget',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF171A21),
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Set a spending limit for this period.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF8C929D)),
                ),
                const SizedBox(height: 26),
                _inputLabel('Budget amount'),
                const SizedBox(height: 8),
                _textField(
                  controller: _amountController,
                  hint: '0.00',
                  icon: Icons.attach_money_rounded,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: const Color(0xFFE9EBEF)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF777D88), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your spending is tracked automatically as you add expenses.',
                          style: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF777D88)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () async {
                      final amount = double.tryParse(_amountController.text.trim());
                      if (amount == null || amount <= 0) {
                        return;
                      }
                      await _saveBudgetAmount(amount);
                      if (context.mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                    ),
                    child: const Text(
                      'Save Budget',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _inputLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF464B54)),
    );
  }

  Widget _textField({
    required String hint,
    required IconData icon,
    TextEditingController? controller,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFB0B4BC), fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF8B9099)),
        filled: true,
        fillColor: const Color(0xFFF7F8FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE8EAEF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF171A21), width: 1.3),
        ),
      ),
    );
  }

  Color _getBudgetColor(double percentage) {
    if (percentage >= 1.0) return const Color(0xFFD84B4B);
    if (percentage >= 0.8) return const Color(0xFFE39B3D);
    return const Color(0xFF3F9B72);
  }

  String _formatDate(DateTime date) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }
}