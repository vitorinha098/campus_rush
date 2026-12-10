// Adaptado da Explosao do exemplo "Chuva de Meteoros" (Aula 8, Moodle PROGMOB).
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'dart:ui' show FilterQuality;

import '../campus_rush_game.dart';

/// Animação curta mostrada quando o estudante bate num obstáculo.
class Impacto extends SpriteAnimationComponent
    with HasGameReference<CampusRushGame> {
  Impacto({required super.position})
      : super(
          size: Vector2.all(64),
          anchor: Anchor.center,
          priority: 20, // desenhada por cima dos outros objetos
          removeOnFinish: true, // remove-se quando a animação acaba
        );

  @override
  Future<void> onLoad() async {
    paint.filterQuality = FilterQuality.none; // pixel art sem suavização
    // impacto.png: 6 frames de 32x32 lado a lado.
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('impacto.png'),
      SpriteAnimationData.sequenced(
        amount: 6,
        stepTime: 0.05,
        textureSize: Vector2.all(32),
        loop: false,
      ),
    );
  }
}
