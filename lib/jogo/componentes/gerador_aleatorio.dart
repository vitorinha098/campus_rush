import 'dart:math';
import 'package:flame/components.dart';
import '../campus_rush_game.dart';
import 'colecionavel.dart';
import 'obstaculo.dart';

/// Gerador aleatório de obstáculos e créditos, feito com o SpawnComponent
/// (Aula 8). O período vem de game_config (spawnRate, em segundos).
class GeradorAleatorio {
  static final Random random = Random();

  /// 70% obstáculo, 25% crédito, 5% crédito dourado.
  /// Recebe um número entre 0 e 1 (separado para poder ser testado).
  static String escolherTipo(double r) {
    if (r < 0.70) return 'obstaculo';
    if (r < 0.95) return 'credito';
    return 'dourado';
  }

  static SpawnComponent criar(CampusRushGame jogo) {
    return SpawnComponent(
      period: jogo.config.spawnRate,
      selfPositioning: true, // a posição vem da factory
      factory: (_) {
        // escolhe uma das 3 faixas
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
