import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../models/transaction_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountVm = context.watch<AccountViewModel>();
    final account = accountVm.account;
    final transactions = accountVm.transactions;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        title: const Text('Historique des transactions'),
      ),
      body: account == null
          ? const Center(child: CircularProgressIndicator())
          : transactions.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucune transaction',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) =>
                  _TransactionCard(tx: transactions[i], accountId: account.id),
            ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final TransactionModel tx;
  final String accountId;
  const _TransactionCard({required this.tx, required this.accountId});

  @override
  Widget build(BuildContext context) {
    final isDebit = tx.fromAccountId == accountId;
    final fmt = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA');
    final dateFmt = DateFormat('dd MMM yyyy à HH:mm', 'fr_FR');

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDebit ? Colors.red.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isDebit ? Icons.arrow_upward : Icons.arrow_downward,
                color: isDebit ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.description ??
                        (isDebit ? 'Transfert envoyé' : 'Transfert reçu'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateFmt.format(tx.createdAt),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  if (tx.fees > 0)
                    Text(
                      'Frais : ${fmt.format(tx.fees)}',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isDebit ? '-' : '+'}${fmt.format(tx.amount)}',
                  style: TextStyle(
                    color: isDebit ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: tx.status == 'success'
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tx.status == 'success' ? 'Réussi' : 'Échoué',
                    style: TextStyle(
                      fontSize: 11,
                      color: tx.status == 'success' ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
