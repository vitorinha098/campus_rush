import 'package:campus_rush/ecras/ecra_perfil.dart';
import 'package:campus_rush/jogo/niveis.dart';
import 'package:campus_rush/modelos/configuracao_jogo_modelo.dart';
import 'package:campus_rush/modelos/pontuacao_modelo.dart';
import 'package:campus_rush/modelos/progresso_modelo.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testes unitários dos modelos e regras de pontuação (Elemento 2).
void main() {
  group('Modelos', () {
    test('PontuacaoModelo converte corretamente de e para Map', () {
      final original = PontuacaoModelo(
        id: 'score_01',
        userId: 'user_123',
        username: 'Vitoria',
        score: 450,
        levelReached: 2,
        concluido: true,
        estrelas: 3,
        timestamp: DateTime(2026, 12, 4, 14, 30),
      );

      final copia = PontuacaoModelo.fromMap('score_01', original.toMap());

      expect(copia.userId, 'user_123');
      expect(copia.username, 'Vitoria');
      expect(copia.score, 450);
      expect(copia.levelReached, 2);
      expect(copia.estrelas, 3);
      expect(copia.concluido, isTrue);
    });

    test('ConfiguracaoJogoModelo usa valores por defeito e aceita inteiros', () {
      final vazio = ConfiguracaoJogoModelo.fromMap({});
      expect(vazio.baseSpeed, 200.0);
      expect(vazio.spawnRate, 1.2);
      expect(vazio.tempoExtra, 0.0);

      // O admin pode gravar 250 (int) em vez de 250.0
      final doAdmin = ConfiguracaoJogoModelo.fromMap({'baseSpeed': 250, 'tempoExtra': 5});
      expect(doAdmin.baseSpeed, 250.0);
      expect(doAdmin.tempoExtra, 5.0);
    });

    test('ProgressoModelo soma o melhor de cada nível e sabe o que está desbloqueado', () {
      final progresso = ProgressoModelo.fromMap({
        'desbloqueado': 3,
        'moedasEcts': 40,
        'niveis': {
          '1': {'estrelas': 3, 'melhor': 800},
          '2': {'estrelas': 1, 'melhor': 350},
        },
      });

      expect(progresso.pontuacaoTotal, 1150);
      expect(progresso.totalEstrelas, 4);
      expect(progresso.estaDesbloqueado(3), isTrue);
      expect(progresso.estaDesbloqueado(4), isFalse);
      expect(progresso.melhorDoNivel(5), 0);
    });
  });

  group('Regras dos níveis', () {
    test('Estrelas dependem da fração de tempo que sobrou', () {
      final nivel1 = nivelPorNumero(1); // 60 s
      expect(nivel1.calcularEstrelas(18), 3); // 30%
      expect(nivel1.calcularEstrelas(9), 2); // 15%
      expect(nivel1.calcularEstrelas(5), 1);
    });

    test('Cada nível é mais rápido e tem obstáculos mais frequentes que o anterior', () {
      for (var i = 1; i < niveis.length; i++) {
        expect(niveis[i].multVelocidade, greaterThan(niveis[i - 1].multVelocidade));
        expect(niveis[i].intervaloSpawn, lessThan(niveis[i - 1].intervaloSpawn));
      }
      expect(nivelPorNumero(99).numero, niveis.length); // fora dos limites → último
    });

    test('validarNomeUtilizador rejeita nomes vazios, curtos e longos', () {
      expect(validarNomeUtilizador(''), isNotNull);
      expect(validarNomeUtilizador('   '), isNotNull);
      expect(validarNomeUtilizador('ab'), isNotNull);
      expect(validarNomeUtilizador('a' * 21), isNotNull);
      expect(validarNomeUtilizador('Vitoria'), isNull);
    });
  });
}
