import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../modelos/utilizador_modelo.dart';
import '../servicos/auth_servico.dart';

/// Guarda o estado de autenticação e avisa a interface quando muda.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._servico) {
    _subUid = _servico.uidStream.listen(_aoMudarUid);
  }

  final AuthServico _servico;
  StreamSubscription<String?>? _subUid;
  StreamSubscription<UtilizadorModelo?>? _subPerfil;

  String? _uid;
  UtilizadorModelo? _perfil;
  bool _inicializado = false;
  bool _foiBloqueado = false;

  /// false enquanto não sabemos se há sessão.
  bool get inicializado => _inicializado;
  bool get estaAutenticado => _uid != null;
  UtilizadorModelo? get perfil => _perfil;
  bool get isAdmin => _perfil?.isAdmin ?? false;

  /// Há sessão, mas o perfil ainda não chegou do Firestore.
  bool get aCarregarPerfil => _uid != null && _perfil == null;

  /// true se a sessão foi terminada por a conta estar bloqueada.
  bool get foiBloqueado => _foiBloqueado;

  void _aoMudarUid(String? uid) {
    _uid = uid;
    _perfil = null;
    _subPerfil?.cancel();
    _subPerfil = null;

    if (uid == null) {
      _inicializado = true;
      notifyListeners();
      return;
    }
    _subPerfil = _servico.perfilStream(uid).listen(_aoMudarPerfil);
  }

  void _aoMudarPerfil(UtilizadorModelo? perfil) {
    _perfil = perfil;
    _inicializado = true;
    if (perfil != null && perfil.isBlocked) {
      _foiBloqueado = true;
      _servico.logout(); // expulsa a conta bloqueada
    }
    notifyListeners();
  }

  // Cada ação devolve null se correu bem, ou a mensagem de erro a mostrar.

  Future<String?> login(String email, String password) {
    _foiBloqueado = false;
    return _executar(
      () => _servico.login(email: email.trim(), password: password),
    );
  }

  Future<String?> registar(String email, String password, String username) {
    return _executar(
      () => _servico.registar(
        email: email.trim(),
        password: password,
        username: username.trim(),
      ),
    );
  }

  Future<String?> recuperarPassword(String email) {
    return _executar(() => _servico.recuperarPassword(email.trim()));
  }

  Future<void> logout() => _servico.logout();

  Future<String?> _executar(Future<void> Function() acao) async {
    try {
      await acao();
      return null;
    } on FirebaseAuthException catch (e) {
      return _traduzir(e.code);
    } on FirebaseException catch (e) {
      return e.code == 'permission-denied'
          ? 'Não tens permissão para fazer isto.'
          : 'Erro ao comunicar com o servidor.';
    } catch (_) {
      return 'Ocorreu um erro inesperado.';
    }
  }

  String _traduzir(String codigo) {
    switch (codigo) {
      case 'invalid-email':
        return 'O e-mail não é válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou palavra-passe incorretos.';
      case 'email-already-in-use':
        return 'Já existe uma conta com este e-mail.';
      case 'weak-password':
        return 'A palavra-passe é demasiado fraca (mínimo 6 caracteres).';
      case 'network-request-failed':
        return 'Sem ligação à internet.';
      case 'too-many-requests':
        return 'Demasiadas tentativas. Tenta mais tarde.';
      default:
        return 'Erro de autenticação ($codigo).';
    }
  }

  @override
  void dispose() {
    _subUid?.cancel();
    _subPerfil?.cancel();
    super.dispose();
  }
}