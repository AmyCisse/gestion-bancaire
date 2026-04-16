// PATTERN SINGLETON : une seule instance de l'utilisateur authentifié

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  // ─── Singleton ────────────────────────────────────────────────
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();
  // ──────────────────────────────────────────────────────────────

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Connexion
  Future<UserModel?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final doc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data()!, doc.id);
        return _currentUser;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Inscription
  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String name,
    String role = 'client',
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = UserModel(
        uid: credential.user!.uid,
        name: name,
        email: email,
        role: role,
      );
      await _firestore.collection('users').doc(user.uid).set(user.toMap());
      _currentUser = user;
      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
  }

  // Charger l'utilisateur courant depuis Firestore
  Future<UserModel?> loadCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    final doc = await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();
    if (doc.exists) {
      _currentUser = UserModel.fromMap(doc.data()!, doc.id);
      return _currentUser;
    }
    return null;
  }
}
