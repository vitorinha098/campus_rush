import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../campus_rush_game.dart';
import 'estudante.dart';

/// Crédito ECTS a girar (sprites do Elemento 3, adaptados do exemplo
/// "Chuva de Meteoros" da Aula 8). Os verdes valem 1 moeda; os dourados,
/// mais raros, valem 5. As moedas dão pontos e acumulam no saldo ECTS.
/// Spritesheets `credito.png` e `credito_dourado.png`: 6 frames de 32x32.
class MoedaEctsComponent extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<CampusRushGame> {
  static const String imagem = 'credito.png';
  static const String imagemDourada = 'credito_dourado.png';
  static const int valorNormal = 1;
  static const int valorDourado = 5;

  final bool dourada;

  MoedaEctsComponent({required Vector2 posicaoInicial, this.dourada = false})
      : super(position: posicaoInicial, size: Vector2.all(48), anchor: Anchor.center);

  /// Cria uma moeda normal ou dourada (10% das vezes; mais com a Cafetaria).
  factory MoedaEctsComponent.aleatoria(
    Vector2 posicao,
    Random random, {
    double probabilidadeDourada = 0.1,
  }) =>
      MoedaEctsComponent(
        posicaoInicial: posicao,
        dourada: random.nextDouble() < probabilidadeDourada,
      );

  int get valor => dourada ? valorDourado : valorNormal;

  @override
  Future<void> onLoad() async {
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache(dourada ? imagemDourada : imagem),
      SpriteAnimationData.sequenced(amount: 6, stepTime: 0.1, textureSize: Vector2.all(32)),
    );
    paint.filterQuality = FilterQuality.none;
    add(CircleHitbox(collisionType: CollisionType.passive));
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is EstudanteComponent) {
      game.apanharMoeda(valor);
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.jogoTerminado) return;
    position.y += game.velocidadeAtual * dt;
    if (position.y > game.size.y + 50) removeFromParent();
  }
}
