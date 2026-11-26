import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../campus_rush_game.dart';

/// Crédito académico (ECTS) que dá pontos extra (como a Estrela da Aula 8).
class Colecionavel extends CircleComponent with HasGameReference<CampusRushGame> {
  static const int valorNormal = 25;
  static const int valorDourado = 100;

  final bool dourado;

  Colecionavel({required super.position, this.dourado = false})
      : super(
          radius: 18,
          anchor: Anchor.center,
          paint: Paint()..color = dourado ? Colors.amber : Colors.green,
        );

  int get valor => dourado ? valorDourado : valorNormal;

  @override
  Future<void> onLoad() async {
    add(CircleHitbox());

    // texto no centro da moeda
    add(TextComponent(
      text: dourado ? '+100' : 'ECTS',
      position: Vector2(18, 18),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
      ),
    ));

    // efeito a "pulsar" para chamar a atenção
    add(ScaleEffect.by(
      Vector2.all(1.15),
      EffectController(duration: 0.4, alternate: true, infinite: true),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += game.velocidadeAtual * dt;

    if (position.y > game.size.y + 50) {
      removeFromParent();
    }
  }
}
