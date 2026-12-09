// Adaptado do Meteoro do exemplo "Chuva de Meteoros" (Aula 8, Moodle PROGMOB).
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../campus_rush_game.dart';

enum TipoObstaculo { livros, cadeira, poca }

/// Obstáculo que desce pela faixa. Ao tocar no estudante tira uma vida.
class Obstaculo extends SpriteComponent with HasGameReference<CampusRushGame> {
  Obstaculo({required super.position, required this.tipo})
      : super(
          size: Vector2(56, 48),
          anchor: Anchor.center,
        );

  final TipoObstaculo tipo;

  @override
  Future<void> onLoad() async {
    // livros.png, cadeira.png ou poca.png (carregadas no onLoad do jogo)
    sprite = Sprite(game.images.fromCache('${tipo.name}.png'));

    // Passiva: só é testada contra o estudante, não contra os outros objetos.
    add(
      RectangleHitbox(
        size: Vector2(44, 36),
        position: Vector2(6, 6),
        collisionType: CollisionType.passive,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Usa a velocidade atual do jogo (aumenta nas fases 2 e 3).
    position.y += game.velocidadeAtual * dt;

    // Saiu do ecrã: removemos para não acumular objetos.
    if (position.y > game.size.y + 40) {
      removeFromParent();
    }
  }
}
