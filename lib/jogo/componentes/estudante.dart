import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../campus_rush_game.dart';

enum EstadoEstudante { correr, saltar, tropecar }

/// O estudante controlado pelo jogador, em pixel art animada (B5).
///
/// Spritesheet `assets/images/estudante.png` (6 frames de 72x96):
/// 0-3 = a correr, 4 = a saltar, 5 = a tropeçar (tonto).
class EstudanteComponent extends SpriteAnimationGroupComponent<EstadoEstudante>
    with HasGameReference<CampusRushGame> {
  static const String imagem = 'estudante.png';
  static final Vector2 tamanhoFrame = Vector2(72, 96);

  /// Pisca e mostra a cara de tonto enquanto recupera de um tropeção.
  bool aTropecar = false;

  /// No ar: muda de frame, cresce um pouco e a sombra fica para trás.
  bool aSaltar = false;

  double _relogioPiscar = 0;

  EstudanteComponent() : super(size: tamanhoFrame.clone(), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    final folha = game.images.fromCache(imagem);

    SpriteAnimation frames(int inicio, int quantidade, double passo) {
      return SpriteAnimation.fromFrameData(
        folha,
        SpriteAnimationData.range(
          start: inicio,
          end: inicio + quantidade - 1,
          amount: 6,
          stepTimes: List.filled(quantidade, passo),
          textureSize: tamanhoFrame,
        ),
      );
    }

    animations = {
      EstadoEstudante.correr: frames(0, 4, 0.11),
      EstadoEstudante.saltar: frames(4, 1, 1),
      EstadoEstudante.tropecar: frames(5, 1, 1),
    };
    current = EstadoEstudante.correr;

    // Pixel art: sem suavização quando é ampliado (no salto)
    paint.filterQuality = FilterQuality.none;

    // Hitbox mais pequena que o desenho, para as colisões parecerem justas
    add(RectangleHitbox(position: Vector2(16, 34), size: Vector2(40, 52)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _relogioPiscar += dt;

    current = aTropecar
        ? EstadoEstudante.tropecar
        : (aSaltar ? EstadoEstudante.saltar : EstadoEstudante.correr);

    // Cresce um pouco no ar para dar a sensação de salto (vista de cima)
    scale = Vector2.all(aSaltar ? 1.25 : 1.0);

    // A piscar 8 vezes por segundo enquanto recupera do tropeção
    final visivel = !aTropecar || (_relogioPiscar * 8).floor().isEven;
    opacity = visivel ? 1.0 : 0.4;
  }

  @override
  void render(Canvas canvas) {
    // Sombra por baixo dos pés (mais pequena quando está no ar)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - (aSaltar ? 2 : 6)),
        width: aSaltar ? 34 : 50,
        height: aSaltar ? 10 : 14,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );
    super.render(canvas);
  }
}
