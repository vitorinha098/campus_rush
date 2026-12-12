import 'package:campus_rush/ecras/menu/ecra_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/auth_teste.dart';

void main() {
  group('EcraMenu', () {
    testWidgets('jogador vê a saudação e as opções, mas não a de admin',
        (tester) async {
      final servico = FakeAuthServico(uid: 'u1', perfil: perfilDeTeste());
      await abrirEcra(tester, const EcraMenu(), servico);

      expect(find.text('Olá, Ana!'), findsOneWidget);
      expect(find.byKey(const Key('menu_jogar')), findsOneWidget);
      expect(find.byKey(const Key('menu_leaderboard')), findsOneWidget);
      expect(find.byKey(const Key('menu_perfil')), findsOneWidget);
      expect(find.byKey(const Key('menu_definicoes')), findsOneWidget);
      expect(find.byKey(const Key('menu_admin')), findsNothing);
    });

    testWidgets('administrador vê o botão do painel de administração',
        (tester) async {
      final servico = FakeAuthServico(
        uid: 'u1',
        perfil: perfilDeTeste(username: 'Chefe', role: 'admin'),
      );
      await abrirEcra(tester, const EcraMenu(), servico);

      expect(find.text('Olá, Chefe!'), findsOneWidget);
      expect(find.byKey(const Key('menu_admin')), findsOneWidget);
    });

    testWidgets('terminar sessão pede confirmação antes de sair',
        (tester) async {
      final servico = FakeAuthServico(uid: 'u1', perfil: perfilDeTeste());
      await abrirEcra(tester, const EcraMenu(), servico);

      // Abre o diálogo e cancela: a sessão não pode terminar.
      await tester.tap(find.byKey(const Key('menu_logout')));
      await tester.pumpAndSettle();
      expect(find.text('Tens a certeza de que queres sair?'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(servico.logoutChamado, isFalse);

      // Abre outra vez e confirma: agora termina.
      await tester.tap(find.byKey(const Key('menu_logout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmar_logout')));
      await tester.pumpAndSettle();

      expect(servico.logoutChamado, isTrue);
    });
  });
}
