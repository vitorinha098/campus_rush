import 'package:campus_rush/modelos/utilizador_modelo.dart';
import 'package:campus_rush/providers/auth_provider.dart';
import 'package:campus_rush/servicos/auth_servico.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// AuthServico falso para os testes.
///
/// O AuthServico a sério fala com o Firebase, que não está inicializado
/// nos testes. Como o AuthProvider só depende da "forma" do serviço,
/// basta um substituto que devolve dados fixos e regista o que lhe pedem.
class FakeAuthServico implements AuthServico {
  FakeAuthServico({this.uid, this.perfil, this.erroLogin});

  /// uid da sessão ativa (null = ninguém autenticado).
  final String? uid;

  /// Perfil devolvido pelo "Firestore" falso.
  final UtilizadorModelo? perfil;

  /// Se não for null, o login falha com este erro.
  final FirebaseAuthException? erroLogin;

  int chamadasLogin = 0;
  String? ultimoEmail;
  String? ultimaPassword;
  bool logoutChamado = false;

  @override
  Stream<String?> get uidStream => Stream<String?>.value(uid);

  @override
  Stream<UtilizadorModelo?> perfilStream(String uid) =>
      Stream<UtilizadorModelo?>.value(perfil);

  @override
  Future<void> login({required String email, required String password}) async {
    chamadasLogin++;
    ultimoEmail = email;
    ultimaPassword = password;
    if (erroLogin != null) throw erroLogin!;
  }

  @override
  Future<void> logout() async {
    logoutChamado = true;
  }

  @override
  Future<void> registar({
    required String email,
    required String password,
    required String username,
  }) async {}

  @override
  Future<void> recuperarPassword(String email) async {}
}

/// Cria um perfil de teste ('player' ou 'admin').
UtilizadorModelo perfilDeTeste({String username = 'Ana', String role = 'player'}) {
  return UtilizadorModelo(
    uid: 'u1',
    email: 'ana@iscte.pt',
    username: username,
    role: role,
    isBlocked: false,
    createdAt: DateTime(2026, 12, 1),
  );
}

/// Mostra um ecrã dentro de um MaterialApp, com o AuthProvider ligado
/// ao serviço falso, e espera que as streams entreguem os dados.
Future<void> abrirEcra(
  WidgetTester tester,
  Widget ecra,
  FakeAuthServico servico,
) async {
  // Janela alta para o menu (com o botão de admin) caber sem scroll.
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(servico),
      child: MaterialApp(home: ecra),
    ),
  );
  await tester.pumpAndSettle();
}