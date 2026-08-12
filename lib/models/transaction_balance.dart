class TransactionBalance {
  double totalAmount = 0.0; // current balance
  double totalIncome = 0.0; // lifetime income
  double totalExpense = 0.0; // lifetime expense

  TransactionBalance({
    this.totalAmount = 0.0,
    this.totalIncome = 0.0,
    this.totalExpense = 0.0,
  });

  void addIncome(double amount) {
    totalAmount += amount;
    totalIncome += amount;
  }

  void addExpense(double amount) {
    totalAmount -= amount;
    totalExpense += amount;
  }

  // Reverses the effect of a previously-added income transaction
  // (e.g. when that transaction is deleted).
  void removeIncome(double amount) {
    totalAmount -= amount;
    totalIncome -= amount;
  }

  // Reverses the effect of a previously-added expense transaction
  // (e.g. when that transaction is deleted).
  void removeExpense(double amount) {
    totalAmount += amount;
    totalExpense -= amount;
  }

  void reset() {
    totalAmount = 0.0;
    totalIncome = 0.0;
    totalExpense = 0.0;
  }
  // ---- JSON ----
  Map<String, dynamic> toJson() => {
        'totalAmount': totalAmount,
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
      };

  factory TransactionBalance.fromJson(Map<String, dynamic> json) =>
      TransactionBalance(
        totalAmount: (json['totalAmount'] as num).toDouble(),
        totalIncome: (json['totalIncome'] as num).toDouble(),
        totalExpense: (json['totalExpense'] as num).toDouble(),
      );
}