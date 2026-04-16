// lib/services/account_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/account_model.dart';
import '../patterns/transfer_strategy.dart';
import '../models/transaction_model.dart';

class AccountService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Stream temps réel du compte d'un utilisateur ─────────────
  Stream<AccountModel?> watchAccount(String userId) {
    return _db
        .collection('accounts')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          return AccountModel.fromMap(
            snap.docs.first.data(),
            snap.docs.first.id,
          );
        });
  }

  // ─── Récupérer un compte par ID ────────────────────────────────
  Future<AccountModel?> getAccountById(String accountId) async {
    final doc = await _db.collection('accounts').doc(accountId).get();
    if (!doc.exists) return null;
    return AccountModel.fromMap(doc.data()!, doc.id);
  }

  // ─── Récupérer un compte par numéro ───────────────────────────
  Future<AccountModel?> getAccountByNumber(String accountNumber) async {
    final snap = await _db
        .collection('accounts')
        .where('accountNumber', isEqualTo: accountNumber)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return AccountModel.fromMap(snap.docs.first.data(), snap.docs.first.id);
  }

  // ─── Créer un compte ──────────────────────────────────────────
  Future<AccountModel> createAccount({
    required String userId,
    required String type,
    double initialBalance = 0,
  }) async {
    final accountNumber = _generateAccountNumber();
    final account = AccountModel(
      id: '',
      userId: userId,
      accountNumber: accountNumber,
      balance: initialBalance,
      type: type,
      status: 'active',
      createdAt: DateTime.now(),
    );
    final ref = await _db.collection('accounts').add(account.toMap());
    return AccountModel.fromMap(account.toMap(), ref.id);
  }

  // ─── Suspendre / Réactiver / Supprimer un compte ──────────────
  Future<void> updateAccountStatus(String accountId, String status) async {
    await _db.collection('accounts').doc(accountId).update({'status': status});
  }

  // ─── Tous les comptes (admin) ──────────────────────────────────
  Stream<List<AccountModel>> watchAllAccounts() {
    return _db
        .collection('accounts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => AccountModel.fromMap(d.data(), d.id))
              .toList(),
        );
  }

  // ─── Transfert d'argent ───────────────────────────────────────
  Future<void> transferMoney({
    required String fromAccountId,
    required String toAccountNumber,
    required double amount,
  }) async {
    // Récupérer le compte source
    final fromAccount = await getAccountById(fromAccountId);
    if (fromAccount == null) throw Exception('Compte source introuvable');
    if (fromAccount.status != 'active')
      throw Exception('Compte source suspendu');

    // Calculer les frais via le pattern Stratégie
    final strategy = TransferContext(fromAccount.type);
    final fees = strategy.getFee(amount);
    final totalDebit = amount + fees;

    if (fromAccount.balance < totalDebit) {
      throw Exception(
        'Solde insuffisant (besoin: $totalDebit, disponible: ${fromAccount.balance})',
      );
    }

    // Récupérer le compte destination
    final toAccount = await getAccountByNumber(toAccountNumber);
    if (toAccount == null) throw Exception('Compte destinataire introuvable');
    if (toAccount.status != 'active')
      throw Exception('Compte destinataire suspendu');

    // Transaction atomique Firestore
    await _db.runTransaction((txn) async {
      final fromRef = _db.collection('accounts').doc(fromAccountId);
      final toRef = _db.collection('accounts').doc(toAccount.id);

      txn.update(fromRef, {'balance': FieldValue.increment(-totalDebit)});
      txn.update(toRef, {'balance': FieldValue.increment(amount)});

      // Enregistrer la transaction
      final transactionRef = _db.collection('transactions').doc();
      txn.set(
        transactionRef,
        TransactionModel(
          id: transactionRef.id,
          fromAccountId: fromAccountId,
          toAccountId: toAccount.id,
          amount: amount,
          fees: fees,
          type: 'transfer',
          status: 'success',
          createdAt: DateTime.now(),
          description: 'Transfert vers ${toAccount.accountNumber}',
        ).toMap(),
      );
    });
  }

  // ─── Historique des transactions ──────────────────────────────
  Stream<List<TransactionModel>> watchTransactions(String accountId) {
    return _db
        .collection('transactions')
        .where('fromAccountId', isEqualTo: accountId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => TransactionModel.fromMap(d.data(), d.id))
              .toList(),
        );
  }

  // ─── Générateur de numéro de compte ───────────────────────────
  String _generateAccountNumber() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'BK${timestamp.toString().substring(5)}';
  }
}
