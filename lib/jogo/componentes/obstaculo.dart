import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../campus_rush_game.dart';
import '../niveis.dart';
import 'estudante.dart';

/// Dados do sprite de cada tipo: ficheiro, n.º de frames e tamanho do frame.
/// livros.png e cadeira.png: sprites do Elemento 3; os outros: Elemento 2.
const Map<TipoObstaculo, (String, int, double, double)> spritesObstaculos = {
  TipoObstaculo.poca: ('poca.png', 1, 64.0, 40.0),
  TipoObstaculo.sebentas: ('livros.png', 1, 56.0, 48.0),
  TipoObstaculo.sinal: ('sinal.png', 1, 48.0, 64.0),
  TipoObstaculo.colega: ('colega.png', 2, 64.0, 88.0),
  TipoObstaculo.carrinho: ('carrinho.png', 1, 72.0, 56.0),
  TipoObstaculo.cadeira: ('cadeira.png', 1, 56.0, 48.0),
};

/// Obstáculo que desce pela pista. Ao tocar no estudante fá-lo tropeçar
/// (abranda), exceto se for "saltável" e o estudante estiver no ar.
class ObstaculoComponent extends SpriteAnimationComponent
    with CollisionCallbacks, HasGameReference<CampusRushGame> {
  final TipoObstaculo tipo;
  int faixa;

  // Só para obstáculos móveis (colega distraído): muda de faixa de vez em quando
  final Random _random = Random();
  double _tempoAteMudar = 1.2;

  ObstaculoComponent({
    required this.tipo,
    required this.faixa,
    required Vector2 posicaoInicial,
  }) : super(
          position: posicaoInicial,
          size: Vector2(spritesObstaculos[tipo]!.$3, spritesObstaculos[tipo]!.$4),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    final (ficheiro, frames, largura, altura) = spritesObstaculos[tipo]!;
    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache(ficheiro),
      SpriteAnimationData.sequenced(
        amount: frames,
        stepTime: 0.25,
        textureSize: Vector2(largura, altura),
      ),
    );
    paint.filterQuality = FilterQuality.none;

    // Passiva: só é verificada contra hitboxes ativas (o estudante).
    // Um pouco mais pequena que o desenho, para ser justa.
    add(RectangleHitbox(
      position: size * 0.1,
      size: size * 0.8,
      collisionType: CollisionType.passive,
    ));
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is EstudanteComponent && game.deveTropecar(tipo)) {
      game.registarTropeco();
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.jogoTerminado) return;

    position.y += game.velocidadeAtual * dt;

    if (tipo.movel) _moverEntreFaixas(dt);

    if (position.y > game.size.y + 60) removeFromParent();
  }

  void _moverEntreFaixas(double dt) {
    _tempoAteMudar -= dt;
    if (_tempoAteMudar <= 0) {
      _tempoAteMudar = 1.0 + _random.nextDouble();
      final opcoes = [faixa - 1, faixa + 1].where((f) => f >= 0 && f <= 2).toList();
      faixa = opcoes[_random.nextInt(opcoes.length)];
    }
    final alvoX = game.centroDaFaixa(faixa);
    final passo = 110 * dt;
    if ((alvoX - position.x).abs() <= passo) {
      position.x = alvoX;
    } else {
      position.x += alvoX > position.x ? passo : -passo;
    }
  }
}
