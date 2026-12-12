import 'package:campus_rush/ecras/auth/ecra_login.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/auth_teste.dart';

void main() {
  group('EcraLogin', () {
    testWidgets('mostra erros de validação e não chama o serviço',
        (tester) async {
      final servico = FakeAuthServico();
      await abrirEcra(tester, const EcraLogin(), servico);

      // 1) Campos vazios.
      await tester.tap(find.byKey(const Key('login_entrar')));
      await tester.pumpAndSettle();

      expect(find.text('Indica o teu e-mail.'), findsOneWidget);
      expect(find.text('Indica a palavra-passe.'), findsOneWidget);

      // 2) Valores inválidos.
      await tester.enterText(find.byKey(const Key('login_email')), 'abc');
      await tester.enterText(find.byKey(const Key('login_password')), '123');
      await tester.tap(find.byKey(const Key('login_entrar')));
      await tester.pumpAndSettle();

      expect(find.text('E-mail inválido.'), findsOneWidget);
      expect(find.text('Mínimo de 6 caracteres.'), findsOneWidget);

      // A validação falhou sempre, por isso o Firebase nunca foi contactado.
      expect(servico.chamadasLogin, 0);
    });

    testWidgets('credenciais erradas mostram mensagem de erro em português',
        (tester) async {
      final servico = FakeAuthServico(
        erroLogin: FirebaseAuthException(code: 'invalid-credential'),
      );
      await abrirEcra(tester, const EcraLogin(), servico);

      // O e-mail tem espaços à volta: o AuthProvider deve limpá-los.
      await tester.enterText(
        find.byKey(const Key('login_email')),
        '  ana@iscte.pt ',
      );
      await tester.enterText(
        find.byKey(const Key('login_password')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_entrar')));
      await tester.pumpAndSettle();

      expect(servico.chamadasLogin, 1);
      expect(servico.ultimoEmail, 'ana@iscte.pt');
      expect(servico.ultimaPassword, 'password123');
      expect(find.text('E-mail ou palavra-passe incorretos.'), findsOneWidget);
    });
  });
}