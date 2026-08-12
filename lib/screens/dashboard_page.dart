import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/transaction.dart';

class DashboardPage extends StatelessWidget {
  final AppData appData;

  const DashboardPage({super.key, required this.appData});

  List<Transaction> get _allTransactions {
    List<Transaction> all = [];
    for (var account in appData.accounts.accountsList) {
      all.addAll(account.transactionManager.transactionsList);
    }
    all.sort((a, b) => b.date.compareTo(a.date));
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = _allTransactions;
    return Scaffold(
      appBar: AppBar(title: const Text('dashboard')),
      body: allTransactions.isEmpty
          ? const Center(child: Text('No transactions yet.'))
          : ListView.builder(
              itemCount: allTransactions.length,
              itemBuilder: (context, index) {
                final transaction = allTransactions[index];
                return ListTile(
                  leading: Icon(
                    transaction.isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                    color: transaction.isIncome ? Colors.green : Colors.red,
                  ),
                  title: Text(transaction.title),
                  subtitle: Text(transaction.date.toString()),
                  trailing: Text(
                    '${transaction.isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)} DZD',
                    style: TextStyle(
                      color: transaction.isIncome ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
    );
  }
}