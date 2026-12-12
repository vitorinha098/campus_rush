import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../tema.dart';
import '../campus_rush_game.dart';

/// Fundo da pista em pixel art: chão e laterais diferentes em cada nível
/// (calçada e relva, linóleo e cacifos, alcatifa e cadeiras, parquet e
/// estantes, sala de exames e mesas). O chão desce à velocidade do jogo e a
/// porta da sala aparece perto do fim.
class CenarioComponent extends PositionComponent with HasGameReference<CampusRushGame> {
  static const double larguraBerma = 32;
  static const double ladoTile = 64;

  /// Cor das linhas entre faixas em cada nível (contraste com o chão).
  static const List<Color> _coresLinhas = [
    Color(0xFF566C86), // Pátio
    Color(0xFF566C86), // Corredores
    CoresPixel.amarelo, // Anfiteatro
    CoresPixel.amarelo, // Biblioteca
    CoresPixel.vermelho, // Exames
  ];

  static List<String> imagensDoNivel(int nivel) =>
      ['chao_$nivel.png', 'berma_$nivel.png', 'porta.png'];

  late final Sprite _chao;
  late final Sprite _berma;
  late final Sprite _porta;
  final Paint _semSuavizar = Paint()..filterQuality = FilterQuality.none;
  double _deslocamento = 0;

  CenarioComponent() : super(priority: -1); // desenhado por baixo de tudo

  @override
  Future<void> onLoad() async {
    final n = game.nivel.numero;
    _chao = Sprite(game.images.fromCache('chao_$n.png'));
    _berma = Sprite(game.images.fromCache('berma_$n.png'));
    _porta = Sprite(game.images.fromCache('porta.png'));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!game.jogoTerminado) {
      _deslocamento = (_deslocamento + game.velocidadeAtual * dt) % ladoTile;
    }
  }

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    // Arredondado a 4 px (1 pixel da arte) para o chão não "tremer"
    final desl = (_deslocamento / 4).floor() * 4.0;

    for (var y = desl - ladoTile; y < h; y += ladoTile) {
      for (var x = larguraBerma; x < w - larguraBerma; x += ladoTile) {
        _chao.render(canvas, position: Vector2(x, y), size: Vector2.all(ladoTile), overridePaint: _semSuavizar);
      }
      final tamanhoBerma = Vector2(larguraBerma, ladoTile);
      _berma.render(canvas, position: Vector2(0, y), size: tamanhoBerma, overridePaint: _semSuavizar);
      _berma.render(canvas, position: Vector2(w - larguraBerma, y), size: tamanhoBerma, overridePaint: _semSuavizar);
    }

    _desenharLinhasDasFaixas(canvas, w, h, desl);
    _desenharPortaDaSala(canvas, w);
  }

  void _desenharLinhasDasFaixas(Canvas canvas, double w, double h, double desl) {
    final paint = Paint()..color = _coresLinhas[game.nivel.numero - 1];
    final larguraFaixa = (w - 2 * larguraBerma) / 3;
    for (var i = 1; i <= 2; i++) {
      final x = larguraBerma + larguraFaixa * i - 2;
      for (var y = desl - ladoTile; y < h; y += ladoTile / 2) {
        canvas.drawRect(Rect.fromLTWH(x, y, 4, 16), paint);
      }
    }
  }

  /// A porta aparece no topo quando faltam poucos metros e desce até ao estudante.
  void _desenharPortaDaSala(Canvas canvas, double w) {
    final metrosEmFalta = game.nivel.distancia - game.distanciaPercorrida;
    final y = game.posicaoYJogador - metrosEmFalta * CampusRushGame.pixeisPorMetro;
    if (y < -80) return;

    // Parede a toda a largura + porta ao centro
    canvas.drawRect(
      Rect.fromLTWH(0, y - 16, w, 24),
      Paint()..color = const Color(0xFF5A3223),
    );
    final xPorta = w / 2 - 56;
    _porta.render(canvas, position: Vector2(xPorta, y - 64), size: Vector2(112, 72), overridePaint: _semSuavizar);

    final texto = TextPainter(
      text: TextSpan(text: 'SALA', style: estiloTitulo(tamanho: 9, cor: CoresPixel.fundo)),
      textDirection: TextDirection.ltr,
    )..layout();
    // Centro da placa verde: 10 px abaixo do topo do sprite
    texto.paint(canvas, Offset(w / 2 - texto.width / 2, y - 64 + 10 - texto.height / 2));
  }
}
