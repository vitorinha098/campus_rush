import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../modelos/utilizador_modelo.dart';

/// Fala diretamente com o Firebase. Não guarda estado.
class AuthServico {
  AuthServico({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Emite o uid quando alguém entra e null quando sai.
  Stream<String?> get uidStream =>
      _auth.authStateChanges().map((u) => u?.uid);

  /// Emite o perfil em tempo real (se o admin bloquear, a app fica a saber).
  Stream<UtilizadorModelo?> perfilStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
          (doc) => doc.exists
              ? UtilizadorModelo.fromMap(doc.id, doc.data()!)
              : null,
        );
  }

  Future<void> registar({
    required String email,
    required String password,
    required String username,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final novo = UtilizadorModelo(
      uid: cred.user!.uid,
      email: email,
      username: username,
      role: 'player', // todos começam como jogadores
      isBlocked: false,
      createdAt: DateTime.now(),
    );
    await _db.collection('users').doc(novo.uid).set(novo.toMap());
  }

  Future<void> login({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() => _auth.signOut();

  Future<void> recuperarPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }
}