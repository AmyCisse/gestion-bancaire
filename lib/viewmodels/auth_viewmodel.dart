// MVVM - ViewModel pour l'authentification

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService(); // Singleton

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _user?.role == 'admin';
  bool get isAuthenticated => _user != null;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authService.signIn(email, password);
      notifyListeners();
      return _user != null;
    } catch (e) {
      _setError(_friendlyError(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authService.signUp(
        email: email,
        password: password,
        name: name,
      );
      notifyListeners();
      return _user != null;
    } catch (e) {
      _setError(_friendlyError(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }

  Future<void> loadUser() async {
    _user = await _authService.loadCurrentUser();
    notifyListeners();
  }

  String _friendlyError(String error) {
    if (error.contains('user-not-found')) return 'Utilisateur introuvable';
    if (error.contains('wrong-password')) return 'Mot de passe incorrect';
    if (error.contains('email-already-in-use')) return 'Email déjà utilisé';
    if (error.contains('weak-password')) return 'Mot de passe trop faible';
    if (error.contains('invalid-email')) return 'Email invalide';
    return 'Une erreur est survenue. Réessayez.';
  }
}
