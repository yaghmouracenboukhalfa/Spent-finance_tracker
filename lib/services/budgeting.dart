class Budgeting {
  double budgetAmount;
  double spentAmount;
  late DateTime startDate;
  late DateTime endDate;

  Budgeting({
    this.budgetAmount = 0.0,
    this.spentAmount = 0.0,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    this.startDate = startDate ?? DateTime.now();
    this.endDate = endDate ?? DateTime.now().add(const Duration(days: 30));
  }

  void setBudget(double amount) {
    budgetAmount = amount;
  }

  void addExpense(double amount) {
    spentAmount += amount;
  }

  void removeExpense(double amount) {
    spentAmount -= amount;
    if (spentAmount < 0) spentAmount = 0;
  }

  double getRemainingBudget() {
    return budgetAmount - spentAmount;
  }

  void reset() {
    budgetAmount = 0.0;
    spentAmount = 0.0;
    startDate = DateTime.now();
    endDate = DateTime.now().add(const Duration(days: 30));
  }

  void progressReport() {
    double remaining = getRemainingBudget();
    if (remaining < 0) {
      print(
          'You have exceeded your budget by \$${(-remaining).toStringAsFixed(2)}');
    } else {
      print('You have \$${remaining.toStringAsFixed(2)} remaining in your budget');
    }
  }

  // ---- JSON ----
  Map<String, dynamic> toJson() => {
        'budgetAmount': budgetAmount,
        'spentAmount': spentAmount,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      };

  factory Budgeting.fromJson(Map<String, dynamic> json) => Budgeting(
        budgetAmount: (json['budgetAmount'] as num).toDouble(),
        spentAmount: (json['spentAmount'] as num).toDouble(),
        startDate: DateTime.parse(json['startDate']),
        endDate: DateTime.parse(json['endDate']),
      );
}