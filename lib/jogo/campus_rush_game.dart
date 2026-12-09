import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import 'package:flutter/services.dart';
import 'package:flame/collisions.dart';
import 'audio_jogo.dart';
import 'componentes/colecionavel.dart';
import 'componentes/gerador_aleatorio.dart';
import 'componentes/impacto.dart';
import 'componentes/obstaculo.dart';

class CampusRushGame extends FlameGame
    with TapCallbacks, KeyboardEvents, HasCollisionDetection {
  final ConfiguracaoJogoModelo config;
  final void Function(int pontuacaoFinal, int faseAlcancada) aoTerminarJogo;

  // Estado da partida
  int pontuacao = 0;
  int vidas = 3;
  int faseAtual = 1; // 1: Pátio | 2: Corredores (+35%) | 3: Anfiteatro (+70%)
  double velocidadeAtual = 200.0;
  double _acumuladorTempo = 0.0;
  double _deslocamentoChao = 0.0;
  bool jogoTerminado = false;

  // Componentes visuais da tua parte (Cenário dinâmico + Skin NPC temporária)
  late _CenarioCampusComponent _cenario;
  late _EstudanteSkinComponent _jogadorSkin;
  int _faixaAtual = 1; // 0: Esquerda, 1: Centro, 2: Direita

  // Elemento 3: gerador de obstáculos e créditos
  late SpawnComponent _gerador;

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
    _jogadorSkin = _EstudanteSkinComponent();
    _atualizarPosicaoJogador();
    add(_jogadorSkin);

    // 3. Elemento 3: imagens, sons e gerador de obstáculos/créditos.
    // Carregar todas as imagens de uma vez; depois os componentes usam
    // images.fromCache(...) sem esperar (como no exemplo da Aula 8).
    await images.loadAll([
      'livros.png',
      'cadeira.png',
      'poca.png',
      'credito.png',
      'credito_dourado.png',
      'impacto.png',
    ]);
    await AudioJogo.carregar();
    AudioJogo.iniciarMusica();

    _gerador = GeradorAleatorio.criar(this);
    add(_gerador);
  }

  @override
  void onRemove() {
    AudioJogo.pararMusica();
    super.onRemove();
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

    // Move as linhas da pista conforme a velocidade atual (mostra o aumento de dificuldade!)
    _deslocamentoChao = (_deslocamentoChao + velocidadeAtual * dt) % 80;

    // Incrementa pontuação com base na sobrevivência e fase
    _acumuladorTempo += dt;
    if (_acumuladorTempo >= 0.1) {
      pontuacao += (1 * faseAtual);
      _acumuladorTempo = 0.0;
      _verificarProgressaoFase();
    }
  }

  /// Controla as 3 fases de dificuldade definidas na proposta
  void _verificarProgressaoFase() {
    if (pontuacao >= 600 && faseAtual < 3) {
      faseAtual = 3; // Fase 3: Anfiteatro (velocidade máxima +70%)
      velocidadeAtual = config.baseSpeed * 1.70;
      _aplicarDificuldade();
    } else if (pontuacao >= 250 && faseAtual < 2) {
      faseAtual = 2; // Fase 2: Corredores (+35% velocidade)
      velocidadeAtual = config.baseSpeed * 1.35;
      _aplicarDificuldade();
    }
  }

  /// Elemento 3: nas fases 2 e 3 aparecem objetos mais vezes.
  void _aplicarDificuldade() {
    // O period só pode ser alterado depois de o spawner estar carregado.
    if (isLoaded && _gerador.isLoaded) {
      _gerador.period = GeradorAleatorio.periodoParaFase(config.spawnRate, faseAtual);
    }
  }

  /// Elemento 3: chamado pelo estudante quando bate num obstáculo.
  void obstaculoAtingido(Obstaculo obstaculo) {
    if (jogoTerminado) return;
    add(Impacto(position: obstaculo.position.clone()));
    obstaculo.removeFromParent();
    AudioJogo.tocar('colisao.wav');
    registarDano();
  }

  /// Elemento 3: chamado pelo estudante quando apanha um crédito.
  void apanharCredito(Colecionavel credito) {
    if (jogoTerminado) return;
    credito.removeFromParent();
    AudioJogo.tocar('credito.wav');
    adicionarCreditos(credito.valor);
  }

  /// Permite mover o estudante entre as 3 faixas ao tocar no ecrã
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

  /// Permite também mover o estudante com as setas do teclado ou teclas A/D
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

  /// Método público para o Elemento 3 chamar quando houver colisão com obstáculo
  void registarDano() {
    if (jogoTerminado) return;
    vidas--;
    if (vidas <= 0) {
      terminarPartida();
    }
  }

  /// Método público para o Elemento 3 chamar ao apanhar créditos académicos
  void adicionarCreditos(int valor) {
    if (jogoTerminado) return;
    pontuacao += valor;
    _verificarProgressaoFase();
  }

  void pausarJogo() {
    pauseEngine();
    AudioJogo.pausarMusica();
    if (hasLayout) overlays.add('PausaOverlay');
  }

  void retomarJogo() {
    if (hasLayout) overlays.remove('PausaOverlay');
    resumeEngine();
    AudioJogo.retomarMusica();
  }

  void terminarPartida() {
    jogoTerminado = true;
    AudioJogo.pararMusica();
    AudioJogo.tocar('game_over.wav');
    pauseEngine();
    if (hasLayout) overlays.add('GameOverOverlay');
    aoTerminarJogo(pontuacao, faseAtual);
  }

  void reiniciarPartida() {
    if (hasLayout) {
      overlays.remove('GameOverOverlay');
      overlays.remove('PausaOverlay');
    }
    pontuacao = 0;
    vidas = config.initialLives;
    faseAtual = 1;
    velocidadeAtual = config.baseSpeed;
    _acumuladorTempo = 0.0;
    _faixaAtual = 1;
    jogoTerminado = false;
    // Elemento 3: limpar os objetos da partida anterior e repor a dificuldade
    removeAll(children.where((c) => c is Obstaculo || c is Colecionavel || c is Impacto).toList());
    _aplicarDificuldade();
    AudioJogo.iniciarMusica();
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

    // Cores e detalhes específicos para cada uma das 3 fases
    Color corPista;
    Color corBermas;
    Color corLinhas;
    String tituloFase;

    switch (gameRef.faseAtual) {
      case 2: // Fase 2: Corredores interiores
        corPista = const Color(0xFF334155); // Cinzento ardósia
        corBermas = const Color(0xFF0284C7); // Paredes azuis dos corredores
        corLinhas = Colors.white70;
        tituloFase = 'FASE 2: CORREDORES (+35% VEL)';
        break;
      case 3: // Fase 3: Anfiteatro
        corPista = const Color(0xFF4C1D95); // Roxo intenso
        corBermas = const Color(0xFFB45309); // Bancadas madeira/âmbar
        corLinhas = const Color(0xFFFBBF24); // Linhas douradas
        tituloFase = 'FASE 3: ANFITEATRO (VEL. MÁXIMA)';
        break;
      default: // Fase 1: Pátio exterior
        corPista = const Color(0xFF1E293B); // Asfalto escuro
        corBermas = const Color(0xFF15803D); // Relva verde do pátio
        corLinhas = Colors.white38;
        tituloFase = 'FASE 1: PÁTIO';
    }

    // 1. Pista principal
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = corPista);

    // 2. Bermas laterais temáticas (relva / paredes / bancadas)
    const larguraBerma = 24.0;
    canvas.drawRect(Rect.fromLTWH(0, 0, larguraBerma, h), Paint()..color = corBermas);
    canvas.drawRect(Rect.fromLTWH(w - larguraBerma, 0, larguraBerma, h), Paint()..color = corBermas);

    // 3. Linhas tracejadas das 3 faixas em movimento (dá a sensação real de velocidade!)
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

    // 4. Indicador discreto da fase atual no topo do cenário
    final textPainter = TextPainter(
      text: TextSpan(
        text: tituloFase,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.75),
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset((w - textPainter.width) / 2, 68),
    );
  }
}

/// Skin visual de estudante universitário visto de cima/costas (mochila, casaco, cabeça)
class _EstudanteSkinComponent extends PositionComponent
    with CollisionCallbacks, HasGameReference<CampusRushGame> {
  _EstudanteSkinComponent()
      : super(size: Vector2(54, 72), anchor: Anchor.center, priority: 10);

  // Elemento 3: hitbox e colisões, como o Jogador do exemplo da Aula 8.
  @override
  Future<void> onLoad() async {
    // Hitbox mais pequena do que o desenho (ignora as margens).
    add(RectangleHitbox(size: Vector2(40, 60), position: Vector2(7, 6)));
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Obstaculo) {
      game.obstaculoAtingido(other);
    } else if (other is Colecionavel) {
      game.apanharCredito(other);
    }
  }

  @override
  void render(Canvas canvas) {
    // Sombra no chão
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.x / 2, size.y - 6), width: 44, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );

    // Braços / Ombros (Casaco universitário azul)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 24, size.x - 8, 30),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF0284C7),
    );

    // Mochila nas costas (Laranja/Vermelha)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(11, 28, size.x - 22, 28),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFEA580C),
    );

    // Detalhe fecho da mochila
    canvas.drawLine(
      Offset(15, 36),
      Offset(size.x - 15, 36),
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2,
    );

    // Cabeça / Cabelo
    canvas.drawCircle(
      Offset(size.x / 2, 16),
      13,
      Paint()..color = const Color(0xFFFDE68A), // Pele
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.x / 2, 16), radius: 13),
      3.14,
      3.14,
      true,
      Paint()..color = const Color(0xFF1E1B4B), // Cabelo escuro
    );
  }
}