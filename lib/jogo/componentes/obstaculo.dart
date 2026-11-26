import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../campus_rush_game.dart';

enum TipoObstaculo { livros, cadeira, poca }

/// Obstáculo que desce pela faixa (como o Meteoro da Aula 8).
/// A colisão com o estudante é tratada no componente do estudante.
class Obstaculo extends PositionComponent with HasGameReference<CampusRushGame> {
  final TipoObstaculo tipo;

  Obstaculo({required super.position, required this.tipo})
      : super(size: Vector2(56, 48), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    // usa a velocidade atual do jogo (aumenta nas fases 2 e 3)
    position.y += game.velocidadeAtual * dt;

    if (position.y > game.size.y + 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (tipo == TipoObstaculo.livros) {
      // pilha de 3 livros
      canvas.drawRect(Rect.fromLTWH(4, 34, 48, 13), Paint()..color = Colors.red);
      canvas.drawRect(Rect.fromLTWH(7, 20, 42, 13), Paint()..color = Colors.blue);
      canvas.drawRect(Rect.fromLTWH(10, 6, 36, 13), Paint()..color = Colors.green);
    } else if (tipo == TipoObstaculo.cadeira) {
      final madeira = Paint()..color = Colors.brown;
      canvas.drawRect(Rect.fromLTWH(4, 0, 48, 14), madeira); // costas
      canvas.drawRect(Rect.fromLTWH(2, 20, 52, 10), madeira); // assento
      canvas.drawRect(Rect.fromLTWH(6, 30, 5, 18), madeira); // perna esquerda
      canvas.drawRect(Rect.fromLTWH(45, 30, 5, 18), madeira); // perna direita
    } else {
      // poça de água
      canvas.drawOval(Rect.fromLTWH(0, 12, 56, 32), Paint()..color = Colors.lightBlue);
      canvas.drawOval(Rect.fromLTWH(10, 18, 20, 8), Paint()..color = Colors.white54);
    }
  }
}
