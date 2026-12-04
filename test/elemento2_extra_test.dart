import 'package:campus_rush/ecras/ecra_perfil.dart';
import 'package:campus_rush/jogo/campus_rush_game.dart';
import 'package:campus_rush/jogo/overlays/fim_de_jogo_overlay.dart';
import 'package:campus_rush/modelos/configuracao_jogo_modelo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

CampusRushGame _novoJogo() => CampusRushGame(
      config: ConfiguracaoJogoModelo(initialLives: 3, baseSpeed: 200.0, spawnRate: 1.2),
      aoTerminarJogo: (_, __) {},
    );

void main() {
  group('Testes Unitários extra (Elemento 2)', () {
    // Teste 4: a configuração remota (B8) tem valores seguros por defeito
    test('ConfiguracaoJogoModelo usa valores por defeito e aceita 3.0 como vidas', () {
      final vazio = ConfiguracaoJogoModelo.fromMap({});
      expect(vazio.initialLives, 3);
      expect(vazio.baseSpeed, 200.0);
      expect(vazio.spawnRate, 1.2);

      final doAdmin = ConfiguracaoJogoModelo.fromMap({'initialLives': 5.0, 'baseSpeed': 250});
      expect(doAdmin.initialLives, 5);
      expect(doAdmin.baseSpeed, 250.0);
    });

    // Teste 5: validação do formulário de nome no perfil (RC9)
    test('validarNomeUtilizador rejeita nomes vazios, curtos e longos', () {
      expect(validarNomeUtilizador(''), isNotNull);
      expect(validarNomeUtilizador('   '), isNotNull);
      expect(validarNomeUtilizador('ab'), isNotNull);
      expect(validarNomeUtilizador('a' * 21), isNotNull);
      expect(validarNomeUtilizador('Vitoria'), isNull);
    });

    // Teste 6: invencibilidade - duas colisões seguidas só tiram 1 vida
    test('Depois de uma colisão, o estudante fica invencível por instantes', () {
      final game = _novoJogo();
      game.vidas = 3;

      game.registarDano();
      game.registarDano(); // ainda invencível: ignorado

      expect(game.vidas, 2);
      expect(game.jogoTerminado, isFalse);
    });
  });

  group('Testes de Widget (Elemento 2)', () {
    // Teste de widget 1: ecrã de fim de jogo mostra os dados da partida
    testWidgets('FimDeJogoOverlay mostra pontuação, moedas e aviso de recorde', (tester) async {
      final game = _novoJogo();
      game.adicionarCreditos(120); // 1 moeda ECTS = +120 pts neste teste

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: FimDeJogoOverlay(game: game, novoRecorde: true)),
      ));

      expect(find.text('120 pts'), findsOneWidget);
      expect(find.text('Moedas ECTS: +1'), findsOneWidget);
      expect(find.text('NOVO RECORDE PESSOAL!'), findsOneWidget);
      expect(find.text('Jogar Novamente'), findsOneWidget);
    });

    // Teste de widget 2: sem recorde, o aviso não aparece
    testWidgets('FimDeJogoOverlay não mostra recorde quando não foi batido', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: FimDeJogoOverlay(game: _novoJogo())),
      ));

      expect(find.text('NOVO RECORDE PESSOAL!'), findsNothing);
      expect(find.text('0 pts'), findsOneWidget);
    });
  });
}
