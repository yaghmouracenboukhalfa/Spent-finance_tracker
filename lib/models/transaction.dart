class Transaction {
  final String id; // unique identifier for the transaction
  String title;
  double amount;
  bool isIncome; // true if income, false if expense
  DateTime date;
  String note;
  String category;

  Transaction({
    required this.title,
    required this.isIncome,
    required this.amount,
    required this.date,
    this.note = '',
    this.category = 'other',
  }) : id = DateTime.now().microsecondsSinceEpoch.toString(); // generate a unique id based on timestamp

  @override
  String toString() {
    String sign = isIncome ? '+' : '-';
    return '$title | $sign\$${amount.toStringAsFixed(2)} | $category | $date';
  }
// ---- JSON ----
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isIncome': isIncome,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
        'category': category,
      };

  Transaction.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        title = json['title'],
        isIncome = json['isIncome'],
        amount = (json['amount'] as num).toDouble(),
        date = DateTime.parse(json['date']),
        note = json['note'] ?? '',
        category = json['category'] ?? 'other';
}
