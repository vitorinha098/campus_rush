// Baseado nas colisões do Jogador do exemplo "Chuva de Meteoros" (Aula 8).
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../campus_rush_game.dart';
import 'colecionavel.dart';
import 'obstaculo.dart';

/// Zona de colisão do estudante. É adicionada como filha do componente do
/// jogador (seja qual for o desenho dele) e ocupa o mesmo tamanho.
/// Assim as colisões do Elemento 3 não dependem da classe do estudante.
class HitboxEstudante extends PositionComponent
    with CollisionCallbacks, HasGameReference<CampusRushGame> {
  @override
  Future<void> onLoad() async {
    final pai = parent as PositionComponent;
    size = pai.size;

    // Hitbox um pouco mais pequena do que o desenho (ignora as margens).
    add(RectangleHitbox(size: size * 0.75, position: size * 0.125));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Obstaculo) {
      game.obstaculoAtingido(other);
    } else if (other is Colecionavel) {
      game.apanharCredito(other);
    }
  }
}
