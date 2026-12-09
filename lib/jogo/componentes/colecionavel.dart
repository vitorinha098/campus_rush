// Adaptado da Estrela do exemplo "Chuva de Meteoros" (Aula 8, Moodle PROGMOB).
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';

import '../campus_rush_game.dart';

/// Crédito académico (ECTS) que dá pontos extra. É um sprite animado (moeda a rodar).
class Colecionavel extends SpriteAnimationComponent
    with HasGameReference<CampusRushGame> {
  Colecionavel({required super.position, this.dourado = false})
      : super(
          size: Vector2.all(32),
          anchor: Anchor.center,
        );

  static const int valorNormal = 25;
  static const int valorDourado = 100;

  final bool dourado;

  int get valor => dourado ? valorDourado : valorNormal;

  @override
  Future<void> onLoad() async {
    // credito.png: 6 frames de 32x32 lado a lado.
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache(dourado ? 'credito_dourado.png' : 'credito.png'),
      SpriteAnimationData.sequenced(
        amount: 6,
        stepTime: 0.1,
        textureSize: Vector2.all(32),
      ),
    );
    add(CircleHitbox(collisionType: CollisionType.passive));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += game.velocidadeAtual * dt;

    if (position.y > game.size.y + 40) {
      removeFromParent();
    }
  }
}
