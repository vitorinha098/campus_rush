import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../modelos/configuracao_jogo_modelo.dart';

class CampusRushGame extends FlameGame
    with TapCallbacks, KeyboardEvents, HasCollisionDetection {
  final ConfiguracaoJogoModelo config;
  final void Function(int pontuacaoFinal, int faseAlcancada) aoTerminarJogo;

  // Estado da partida
  int pontuacao = 0;
  int moedasApanhadas = 0; // Contador de moedas ECTS para a loja do Elemento 3
  int vidas = 3;
  int faseAtual = 1; // 1: Pátio | 2: Corredores (+35%) | 3: Anfiteatro (+70%)
  double velocidadeAtual = 200.0;
  double _acumuladorTempo = 0.0;
  double _tempoSpawn = 0.0;
  double _tempoInvencivel = 0.0;
  double _deslocamentoChao = 0.0;
  bool jogoTerminado = false;

  final Random _random = Random();

  // Componentes visuais
  late _CenarioCampusComponent _cenario;
  // Criado logo no construtor (e não em onLoad) para que os testes unitários
  // possam chamar registarDano() sem carregar o jogo.
  final _EstudanteSkinComponent _jogadorSkin = _EstudanteSkinComponent();
  int _faixaAtual = 1; // 0: Esquerda, 1: Centro, 2: Direita

  CampusRushGame({
    required this.config,
    required this.aoTerminarJogo,
  });

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    vidas = config.initialLives;
    velocidadeAtual = config.baseSpeed;

    // 1. Fundo dinâmico que muda nas 3 fases e mostra a velocidade das faixas
    _cenario = _CenarioCampusComponent(this);
    add(_cenario);

    // 2. Skin visual do estudante (mochila, cabeça, camisola)
    _atualizarPosicaoJogador();
    add(_jogadorSkin);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) {
      _atualizarPosicaoJogador();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (jogoTerminado) return;

    atualizarInvencibilidade(dt);

    // Move as linhas da pista conforme a velocidade atual
    _deslocamentoChao = (_deslocamentoChao + velocidadeAtual * dt) % 80;

    // Incrementa pontuação com base na sobrevivência e fase
    _acumuladorTempo += dt;
    if (_acumuladorTempo >= 0.1) {
      pontuacao += (1 * faseAtual);
      _acumuladorTempo = 0.0;
      _verificarProgressaoFase();
    }

    // Gera obstáculos e moedas ECTS periodicamente (mais rápido nas fases avançadas)
    _tempoSpawn += dt;
    // spawnRate vem da configuração remota (editável pelo Admin, requisito B8)
    final intervaloSpawn = max(0.5, config.spawnRate - (faseAtual - 1) * 0.25);
    if (_tempoSpawn >= intervaloSpawn) {
      _tempoSpawn = 0.0;
      _gerarElementoNaPista();
    }
  }

  /// Gera aleatoriamente um obstáculo ou uma moeda ECTS numa das 3 faixas
  void _gerarElementoNaPista() {
    if (size.x <= 0) return;

    final faixaEscolhida = _random.nextInt(3);
    final larguraFaixa = size.x / 3;
    final posX = (larguraFaixa * faixaEscolhida) + (larguraFaixa / 2);

    // 65% probabilidade de obstáculo, 35% de moeda ECTS
    final ehMoeda = _random.nextDouble() < 0.35;

    if (ehMoeda) {
      add(_MoedaEctsComponent(
        gameRef: this,
        faixa: faixaEscolhida,
        posicaoInicial: Vector2(posX, -30),
      ));
    } else {
      add(_ObstaculoCampusComponent(
        gameRef: this,
        faixa: faixaEscolhida,
        tipoFase: faseAtual,
        posicaoInicial: Vector2(posX, -40),
      ));
    }
  }

  /// Controla as 3 fases de dificuldade definidas na proposta
  void _verificarProgressaoFase() {
    if (pontuacao >= 600 && faseAtual < 3) {
      faseAtual = 3; // Fase 3: Anfiteatro (velocidade máxima +70%)
      velocidadeAtual = config.baseSpeed * 1.70;
    } else if (pontuacao >= 250 && faseAtual < 2) {
      faseAtual = 2; // Fase 2: Corredores (+35% velocidade)
      velocidadeAtual = config.baseSpeed * 1.35;
    }
  }

  /// Mover com toque no ecrã
  @override
  void onTapDown(TapDownEvent event) {
    if (jogoTerminado) return;
    final metadeEcra = size.x / 2;
    if (event.localPosition.x < metadeEcra && _faixaAtual > 0) {
      _faixaAtual--;
    } else if (event.localPosition.x >= metadeEcra && _faixaAtual < 2) {
      _faixaAtual++;
    }
    _atualizarPosicaoJogador();
  }

  /// Mover com teclas (Setas Esquerda/Direita ou A/D)
  @override
  KeyEventResult onKeyEvent(
      KeyEvent event,
      Set<LogicalKeyboardKey> keysPressed,
      ) {
    if (jogoTerminado) return KeyEventResult.ignored;

    if (event is KeyDownEvent) {
      if ((event.logicalKey == LogicalKeyboardKey.arrowLeft ||
          event.logicalKey == LogicalKeyboardKey.keyA) &&
          _faixaAtual > 0) {
        _faixaAtual--;
        _atualizarPosicaoJogador();
        return KeyEventResult.handled;
      } else if ((event.logicalKey == LogicalKeyboardKey.arrowRight ||
          event.logicalKey == LogicalKeyboardKey.keyD) &&
          _faixaAtual < 2) {
        _faixaAtual++;
        _atualizarPosicaoJogador();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _atualizarPosicaoJogador() {
    final larguraFaixa = size.x / 3;
    final posX = (larguraFaixa * _faixaAtual) + (larguraFaixa / 2);
    _jogadorSkin.position = Vector2(posX, size.y - 110);
  }

  bool get invencivel => _tempoInvencivel > 0;

  /// Conta o tempo de invencibilidade após uma colisão.
  /// Separado do update() para poder ser testado sem correr o motor.
  void atualizarInvencibilidade(double dt) {
    if (_tempoInvencivel <= 0) return;
    _tempoInvencivel -= dt;
    _jogadorSkin.invencivel = _tempoInvencivel > 0;
  }

  /// Regista dano ao colidir com obstáculo (com 1.2s de proteção para não perder várias vidas seguidas)
  void registarDano() {
    if (jogoTerminado || _tempoInvencivel > 0) return;
    vidas--;
    _tempoInvencivel = 1.2;
    _jogadorSkin.invencivel = true;

    if (vidas <= 0) {
      terminarPartida();
    }
  }

  /// Soma pontos e incrementa o contador de moedas ECTS apanhadas
  void adicionarCreditos(int valor, {bool contarMoeda = true}) {
    if (jogoTerminado) return;
    pontuacao += valor;
    if (contarMoeda) {
      moedasApanhadas++;
    }
    _verificarProgressaoFase();
  }

  void pausarJogo() {
    // Não faz sentido pausar um jogo que já terminou ou já está em pausa
    if (jogoTerminado || paused) return;
    pauseEngine();
    if (hasLayout) overlays.add('PausaOverlay');
  }

  void retomarJogo() {
    if (hasLayout) overlays.remove('PausaOverlay');
    resumeEngine();
  }

  void terminarPartida() {
    jogoTerminado = true;
    pauseEngine();
    if (hasLayout) overlays.add('GameOverOverlay');
    aoTerminarJogo(pontuacao, faseAtual);
  }

  void reiniciarPartida() {
    if (hasLayout) {
      overlays.remove('GameOverOverlay');
      overlays.remove('PausaOverlay');
    }

    // Remove obstáculos e moedas que ficaram na pista da corrida anterior
    children.whereType<_ObstaculoCampusComponent>().toList().forEach(remove);
    children.whereType<_MoedaEctsComponent>().toList().forEach(remove);

    pontuacao = 0;
    moedasApanhadas = 0;
    vidas = config.initialLives;
    faseAtual = 1;
    velocidadeAtual = config.baseSpeed;
    _acumuladorTempo = 0.0;
    _tempoSpawn = 0.0;
    _tempoInvencivel = 0.0;
    _faixaAtual = 1;
    _jogadorSkin.invencivel = false;
    jogoTerminado = false;
    _atualizarPosicaoJogador();
    resumeEngine();
  }
}

/// Fundo dinâmico com 3 temas visuais (Pátio, Corredores, Anfiteatro) e pista animada
class _CenarioCampusComponent extends PositionComponent {
  final CampusRushGame gameRef;

  _CenarioCampusComponent(this.gameRef);

  @override
  void render(Canvas canvas) {
    final w = gameRef.size.x;
    final h = gameRef.size.y;

    Color corPista;
    Color corBermas;
    Color corLinhas;
    String tituloFase;

    switch (gameRef.faseAtual) {
      case 2:
        corPista = const Color(0xFF334155);
        corBermas = const Color(0xFF0284C7);
        corLinhas = Colors.white70;
        tituloFase = 'FASE 2: CORREDORES (+35% VEL)';
        break;
      case 3:
        corPista = const Color(0xFF4C1D95);
        corBermas = const Color(0xFFB45309);
        corLinhas = const Color(0xFFFBBF24);
        tituloFase = 'FASE 3: ANFITEATRO (VEL. MÁXIMA)';
        break;
      default:
        corPista = const Color(0xFF1E293B);
        corBermas = const Color(0xFF15803D);
        corLinhas = Colors.white38;
        tituloFase = 'FASE 1: PÁTIO';
    }

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = corPista);

    const larguraBerma = 24.0;
    canvas.drawRect(Rect.fromLTWH(0, 0, larguraBerma, h), Paint()..color = corBermas);
    canvas.drawRect(Rect.fromLTWH(w - larguraBerma, 0, larguraBerma, h), Paint()..color = corBermas);

    final paintLinha = Paint()
      ..color = corLinhas
      ..strokeWidth = 4;

    final larguraFaixa = w / 3;
    for (int i = 1; i <= 2; i++) {
      final x = larguraFaixa * i;
      for (double y = gameRef._deslocamentoChao - 80; y < h; y += 80) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 40), paintLinha);
      }
    }

    // Barra superior de estado rápido (Vidas, Pontos e Moedas ECTS)
    final infoPainter = TextPainter(
      text: TextSpan(
        text: '$tituloFase\nPts: ${gameRef.pontuacao}   |   Vidas: ${gameRef.vidas}   |   ECTS: ${gameRef.moedasApanhadas}',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.9),
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    infoPainter.paint(
      canvas,
      Offset((w - infoPainter.width) / 2, 68),
    );
  }
}

/// Skin visual de estudante universitário
class _EstudanteSkinComponent extends PositionComponent {
  bool invencivel = false;

  _EstudanteSkinComponent()
      : super(size: Vector2(54, 72), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    // Hitbox um pouco mais pequena que o desenho, para as colisões parecerem justas
    add(RectangleHitbox(position: Vector2(8, 20), size: Vector2(38, 44)));
  }

  @override
  void render(Canvas canvas) {
    // Se acabou de sofrer dano, pisca ligeiramente (opacidade reduzida)
    final opacidade = invencivel ? 0.45 : 1.0;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.x / 2, size.y - 6), width: 44, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.35 * opacidade),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 24, size.x - 8, 30),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF0284C7).withValues(alpha: opacidade),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(11, 28, size.x - 22, 28),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFEA580C).withValues(alpha: opacidade),
    );

    canvas.drawLine(
      Offset(15, 36),
      Offset(size.x - 15, 36),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.7 * opacidade)
        ..strokeWidth = 2,
    );

    canvas.drawCircle(
      Offset(size.x / 2, 16),
      13,
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: opacidade),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.x / 2, 16), radius: 13),
      3.14,
      3.14,
      true,
      Paint()..color = const Color(0xFF1E1B4B).withValues(alpha: opacidade),
    );
  }
}

/// Obstáculo académico que desce pela faixa e tira 1 vida ao colidir
class _ObstaculoCampusComponent extends PositionComponent with CollisionCallbacks {
  final CampusRushGame gameRef;
  final int faixa;
  final int tipoFase;

  _ObstaculoCampusComponent({
    required this.gameRef,
    required this.faixa,
    required this.tipoFase,
    required Vector2 posicaoInicial,
  }) : super(
    position: posicaoInicial,
    size: Vector2(64, 42),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    // Passiva: só é verificada contra hitboxes ativas (o estudante)
    add(RectangleHitbox(collisionType: CollisionType.passive));
  }

  @override
  void onCollisionStart(Set<Vector2> pontos, PositionComponent other) {
    super.onCollisionStart(pontos, other);
    if (other is _EstudanteSkinComponent) {
      gameRef.registarDano();
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.jogoTerminado) return;

    // Desce à velocidade atual do jogo
    position.y += gameRef.velocidadeAtual * dt;

    // Remove quando sai pela parte inferior do ecrã
    if (position.y > gameRef.size.y + 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (tipoFase == 1) {
      // Fase 1 (Pátio): Poça de água azulada
      canvas.drawOval(
        Rect.fromLTWH(0, 6, size.x, size.y - 12),
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.85),
      );
      canvas.drawOval(
        Rect.fromLTWH(10, 12, size.x - 20, size.y - 24),
        Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.6),
      );
    } else if (tipoFase == 2) {
      // Fase 2 (Corredores): Sinal amarelo de piso escorregadio / balde
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(8, 0, size.x - 16, size.y),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFEAB308),
      );
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        8,
        Paint()..color = const Color(0xFFDC2626),
      );
    } else {
      // Fase 3 (Anfiteatro): Pilha de sebentas / mochila caída a vermelho
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(4, 4, size.x - 8, size.y - 8),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFFDC2626),
      );
      canvas.drawRect(
        Rect.fromLTWH(10, 14, size.x - 20, 6),
        Paint()..color = Colors.white70,
      );
    }
  }
}

/// Moeda dourada (Crédito ECTS) que dá +15 pontos e soma +1 moeda para a loja
class _MoedaEctsComponent extends PositionComponent with CollisionCallbacks {
  final CampusRushGame gameRef;
  final int faixa;

  _MoedaEctsComponent({
    required this.gameRef,
    required this.faixa,
    required Vector2 posicaoInicial,
  }) : super(
    position: posicaoInicial,
    size: Vector2(36, 36),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(collisionType: CollisionType.passive));
  }

  @override
  void onCollisionStart(Set<Vector2> pontos, PositionComponent other) {
    super.onCollisionStart(pontos, other);
    if (other is _EstudanteSkinComponent) {
      gameRef.adicionarCreditos(15, contarMoeda: true);
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.jogoTerminado) return;

    position.y += gameRef.velocidadeAtual * dt;

    if (position.y > gameRef.size.y + 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final centro = Offset(size.x / 2, size.y / 2);

    // Círculo dourado exterior
    canvas.drawCircle(
      centro,
      16,
      Paint()..color = const Color(0xFFF59E0B),
    );
    // Círculo interior brilhante
    canvas.drawCircle(
      centro,
      12,
      Paint()..color = const Color(0xFFFDE047),
    );

    // Símbolo da moeda ECTS
    final tp = TextPainter(
      text: const TextSpan(
        text: '€',
        style: TextStyle(
          color: Color(0xFF92400E),
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, Offset(centro.dx - tp.width / 2, centro.dy - tp.height / 2));
  }
}