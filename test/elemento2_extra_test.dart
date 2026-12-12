import 'package:campus_rush/jogo/campus_rush_game.dart';
import 'package:campus_rush/jogo/niveis.dart';
import 'package:campus_rush/jogo/overlays/fim_de_jogo_overlay.dart';
import 'package:campus_rush/modelos/configuracao_jogo_modelo.dart';
import 'package:campus_rush/modelos/melhorias_modelo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _config = ConfiguracaoJogoModelo(baseSpeed: 200, spawnRate: 1.2, tempoExtra: 0);

/// Nível 1: 450 m em 60 s, a 200 px/s = 10 m/s.
CampusRushGame _novoJogo({void Function(ResultadoCorrida)? aoTerminar}) => CampusRushGame(
      config: _config,
      nivel: nivelPorNumero(1),
      aoTerminarJogo: aoTerminar ?? (_) {},
    );

/// Testes da lógica da corrida (sem correr o motor Flame) e do ecrã de fim.
void main() {
  group('Corrida para a Aula', () {
    test('O relógio desce e o estudante avança à velocidade do nível', () {
      final game = _novoJogo();
      game.avancarTempo(1.0);

      expect(game.tempoRestante, closeTo(59.0, 0.001));
      expect(game.distanciaPercorrida, closeTo(10.0, 0.001));
    });

    test('As melhorias da loja dão tempo extra e avanço inicial', () {
      final game = CampusRushGame(
        config: _config,
        nivel: nivelPorNumero(1),
        aoTerminarJogo: (_) {},
        melhorias: MelhoriasModelo.fromMap({'biblioteca': 1, 'residencia': 2}),
      );
      expect(game.tempoRestante, 63.0); // 60 s + 3 s da Biblioteca
      expect(game.distanciaPercorrida, 30.0); // 2 × 15 m da Residência
    });

    test('Tropeçar abranda para 30% e recupera a velocidade em 2 segundos', () {
      final game = _novoJogo();
      game.registarTropeco();
      expect(game.velocidadeAtual, closeTo(60.0, 0.001)); // 30% de 200

      game.avancarTempo(1.0);
      expect(game.fatorVelocidade, closeTo(0.65, 0.001)); // a meio da recuperação

      game.avancarTempo(1.0);
      expect(game.fatorVelocidade, closeTo(1.0, 0.001));
    });

    test('Durante a recuperação não se tropeça duas vezes seguidas', () {
      final game = _novoJogo();
      game.registarTropeco();
      game.registarTropeco();
      expect(game.tropecos, 1);
    });

    test('A saltar evita poças e sebentas, mas não sinais nem colegas', () {
      final game = _novoJogo();
      expect(game.deveTropecar(TipoObstaculo.poca), isTrue); // no chão

      game.saltar();
      expect(game.deveTropecar(TipoObstaculo.poca), isFalse);
      expect(game.deveTropecar(TipoObstaculo.sebentas), isFalse);
      expect(game.deveTropecar(TipoObstaculo.sinal), isTrue);
      expect(game.deveTropecar(TipoObstaculo.colega), isTrue);
    });

    test('Se o tempo acaba antes da sala, chega atrasado e não ganha pontos', () {
      ResultadoCorrida? recebido;
      final game = _novoJogo(aoTerminar: (r) => recebido = r);
      game.tempoRestante = 0.5;

      game.avancarTempo(1.0);

      expect(game.jogoTerminado, isTrue);
      expect(recebido!.chegouATempo, isFalse);
      expect(recebido!.pontos, 0);
      expect(recebido!.estrelas, 0);
    });

    test('Ao chegar à sala a tempo ganha estrelas e pontos', () {
      ResultadoCorrida? recebido;
      final game = _novoJogo(aoTerminar: (r) => recebido = r);
      game.apanharMoeda();
      game.apanharMoeda();
      game.distanciaPercorrida = 449;

      game.avancarTempo(0.5); // +5 m → 454 m ≥ 450 m

      expect(recebido!.chegouATempo, isTrue);
      expect(recebido!.estrelas, 3);
      // 100 (nível 1) + 59.5 s × 10 + 2 moedas × 15
      expect(recebido!.pontos, 100 + 595 + 30);
    });
  });

  group('Testes de Widget - Fim de corrida', () {
    testWidgets('Vitória mostra 3 estrelas, recorde e botão de próximo nível', (tester) async {
      final game = _novoJogo();
      game.distanciaPercorrida = 449;
      game.avancarTempo(0.5);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: FimDeJogoOverlay(game: game, novoRecorde: true, aoProximoNivel: () {}),
        ),
      ));

      expect(find.text('Chegaste a tempo! 🎉'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.text('NOVO RECORDE NESTE NÍVEL!'), findsOneWidget);
      expect(find.text('Próximo Nível'), findsOneWidget);
    });

    testWidgets('Derrota mostra "Chegaste atrasado!" e permite tentar de novo', (tester) async {
      final game = _novoJogo();
      game.tempoRestante = 0.1;
      game.avancarTempo(0.5);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: FimDeJogoOverlay(game: game)),
      ));

      expect(find.text('Chegaste atrasado!'), findsOneWidget);
      expect(find.text('Tentar de Novo'), findsOneWidget);
      expect(find.text('Próximo Nível'), findsNothing);
    });
  });
}
