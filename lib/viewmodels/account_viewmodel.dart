// lib/viewmodels/account_viewmodel.dart
// MVVM - ViewModel pour les comptes et transferts

import 'package:flutter/material.dart';
import '../services/account_service.dart';
import '../models/account_model.dart';
import '../models/transaction_model.dart';

class AccountViewModel extends ChangeNotifier {
  final AccountService _accountService = AccountService();

  AccountModel? _account;
  List<TransactionModel> _transactions = [];
  List<AccountModel> _allAccounts = []; // pour l'admin
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  AccountModel? get account => _account;
  List<TransactionModel> get transactions => _transactions;
  List<AccountModel> get allAccounts => _allAccounts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void clearMessages() { _errorMessage = null; _successMessage = null; notifyListeners(); }

  // ─── Écouter le compte en temps réel ──────────────────────────
  void watchAccount(String userId) {
    _accountService.watchAccount(userId).listen((account) {
      _account = account;
      notifyListeners();
    });
  }

  // ─── Écouter les transactions en temps réel ───────────────────
  void watchTransactions(String accountId) {
    _accountService.watchTransactions(accountId).listen((txList) {
      _transactions = txList;
      notifyListeners();
    });
  }

  // ─── Écouter tous les comptes (admin) ─────────────────────────
  void watchAllAccounts() {
    _accountService.watchAllAccounts().listen((accounts) {
      _allAccounts = accounts;
      notifyListeners();
    });
  }

  // ─── Transfert d'argent ───────────────────────────────────────
  Future<bool> transfer({
    required String fromAccountId,
    required String toAccountNumber,
    required double amount,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;
    try {
      await _accountService.transferMoney(
        fromAccountId: fromAccountId,
        toAccountNumber: toAccountNumber,
        amount: amount,
      );
      _successMessage = 'Transfert effectué avec succès !';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Admin : créer un compte ──────────────────────────────────
  Future<bool> createAccount({
    required String userId,
    required String type,
    double initialBalance = 0,
  }) async {
    _setLoading(true);
    try {
      await _accountService.createAccount(
        userId: userId,
        type: type,
        initialBalance: initialBalance,
      );
      _successMessage = 'Compte créé avec succès !';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Admin : modifier le statut d'un compte ───────────────────
  Future<void> updateStatus(String accountId, String status) async {
    await _accountService.updateAccountStatus(accountId, status);
    _successMessage = 'Statut mis à jour';
    notifyListeners();
  }
}