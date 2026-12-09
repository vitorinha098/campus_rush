// Usa o SpawnComponent como no exemplo "Chuva de Meteoros" (Aula 8, Moodle PROGMOB).
import 'dart:math';

import 'package:flame/components.dart';

import '../campus_rush_game.dart';
import 'colecionavel.dart';
import 'obstaculo.dart';

/// Gerador aleatório de obstáculos e créditos nas 3 faixas.
class GeradorAleatorio {
  static final Random random = Random();

  /// 70% obstáculo, 25% crédito, 5% crédito dourado.
  /// Recebe um número entre 0 e 1 (separado para poder ser testado).
  static String escolherTipo(double r) {
    if (r < 0.70) return 'obstaculo';
    if (r < 0.95) return 'credito';
    return 'dourado';
  }

  /// Segundos entre objetos: o valor de game_config (spawnRate) dividido
  /// pelo aumento de velocidade da fase (1.0, 1.35 ou 1.70). Mínimo 0.3 s.
  static double periodoParaFase(double spawnRate, int fase) {
    final fator = [1.0, 1.35, 1.70][fase.clamp(1, 3) - 1];
    return max(spawnRate / fator, 0.3);
  }

  static SpawnComponent criar(CampusRushGame jogo) {
    return SpawnComponent(
      period: periodoParaFase(jogo.config.spawnRate, 1),
      selfPositioning: true, // a posição vem da factory
      factory: (_) {
        // Escolhe uma das 3 faixas e começa um pouco acima do ecrã.
        final larguraFaixa = jogo.size.x / 3;
        final faixa = random.nextInt(3);
        final posicao = Vector2(larguraFaixa * faixa + larguraFaixa / 2, -40);

        final tipo = escolherTipo(random.nextDouble());
        if (tipo == 'obstaculo') {
          final tipos = TipoObstaculo.values;
          return Obstaculo(position: posicao, tipo: tipos[random.nextInt(tipos.length)]);
        } else if (tipo == 'credito') {
          return Colecionavel(position: posicao);
        } else {
          return Colecionavel(position: posicao, dourado: true);
        }
      },
    );
  }
}
