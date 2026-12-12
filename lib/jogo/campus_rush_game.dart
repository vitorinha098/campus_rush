import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../modelos/configuracao_jogo_modelo.dart';
import '../modelos/melhorias_modelo.dart';
import 'audio_jogo.dart';
import 'componentes/cenario.dart';
import 'componentes/estudante.dart';
import 'componentes/impacto.dart';
import 'componentes/moeda_ects.dart';
import 'componentes/obstaculo.dart';
import 'niveis.dart';

/// "Corrida para a Aula": o estudante tem de chegar à sala antes de o tempo
/// acabar. Tropeçar num obstáculo abranda-o; depois recupera aos poucos.
///
/// Controlos: swipe/toque esquerda-direita para mudar de faixa, swipe para
/// cima para saltar (no teclado: setas/A-D e seta cima/W/espaço).
class CampusRushGame extends FlameGame
    with TapCallbacks, DragCallbacks, KeyboardEvents, HasCollisionDetection {
  /// Conversão entre o mundo do jogo (píxeis) e a distância mostrada (metros).
  static const double pixeisPorMetro = 20;

  /// Ao tropeçar, a velocidade cai para 30% e volta a 100% em
  /// [tempoRecuperacao] segundos (2 s, ou menos com o Ginásio).
  static const double fatorTropeco = 0.3;

  /// Depois de tropeçar há 1 s em que não se volta a tropeçar.
  static const double tempoProtecao = 1.0;

  static const double duracaoSalto = 0.6;
  static const int pontosPorMoeda = 15;

  final ConfiguracaoJogoModelo config;
  final NivelModelo nivel;
  final void Function(ResultadoCorrida resultado) aoTerminarJogo;

  /// Melhorias compradas na loja "O Meu Campus".
  final MelhoriasModelo melhorias;

  // ---------- Estado da corrida ----------
  double tempoRestante;
  double distanciaPercorrida;
  int moedasApanhadas = 0;
  int tropecos = 0;
  double fatorVelocidade = 1.0;
  bool jogoTerminado = false;
  ResultadoCorrida? resultado;

  double _tempoSalto = 0;
  double _tempoProtecao = 0;
  double _tempoSpawn = 0;
  double _tempoHud = 0;
  int _faixaAtual = 1; // 0: esquerda, 1: centro, 2: direita
  Vector2 _arrasto = Vector2.zero();

  final Random _random = Random();

  /// Criado logo no construtor para os testes poderem usar o jogo sem o carregar.
  final EstudanteComponent _jogador = EstudanteComponent();

  /// O HUD (overlay Flutter) reconstrói-se quando este valor muda (~10x/seg).
  final ValueNotifier<int> hudTick = ValueNotifier(0);

  CampusRushGame({
    required this.config,
    required this.nivel,
    required this.aoTerminarJogo,
    this.melhorias = const MelhoriasModelo(),
  })  : tempoRestante = nivel.tempoLimite + config.tempoExtra + melhorias.tempoExtra,
        distanciaPercorrida = melhorias.metrosIniciais;

  // ---------- Valores derivados ----------
  double get tempoTotal => nivel.tempoLimite + config.tempoExtra + melhorias.tempoExtra;
  double get tempoRecuperacao => melhorias.tempoRecuperacao;
  double get velocidadeBase => config.baseSpeed * nivel.multVelocidade;
  double get velocidadeAtual => velocidadeBase * fatorVelocidade;
  double get progresso => (distanciaPercorrida / nivel.distancia).clamp(0.0, 1.0);
  bool get aSaltar => _tempoSalto > 0;
  bool get aRecuperar => _tempoProtecao > 0;
  double get posicaoYJogador => size.y - 120;

  /// As 3 faixas ficam entre as bermas laterais do cenário.
  double centroDaFaixa(int faixa) {
    final larguraFaixa = (size.x - 2 * CenarioComponent.larguraBerma) / 3;
    return CenarioComponent.larguraBerma + larguraFaixa * faixa + larguraFaixa / 2;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Carrega todos os sprites antes de começar (evita "soluços" a meio)
    await images.loadAll([
      EstudanteComponent.imagem,
      MoedaEctsComponent.imagem,
      MoedaEctsComponent.imagemDourada,
      'impacto.png',
      ...spritesObstaculos.values.map((s) => s.$1),
      ...CenarioComponent.imagensDoNivel(nivel.numero),
    ]);
    // Música e efeitos sonoros (Elemento 3). Se o áudio falhar (ex.: browser
    // sem permissão para tocar), o jogo continua sem som.
    try {
      await AudioJogo.carregar();
      AudioJogo.iniciarMusica();
    } catch (e) {
      debugPrint('Áudio indisponível: $e');
    }

    add(CenarioComponent());
    _atualizarPosicaoJogador();
    add(_jogador);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _atualizarPosicaoJogador();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (jogoTerminado) return;

    avancarTempo(dt);

    _tempoSpawn += dt;
    // spawnRate (admin) ajusta todos os níveis: 1.2 = normal
    final intervalo = max(0.3, nivel.intervaloSpawn * config.spawnRate / 1.2);
    if (_tempoSpawn >= intervalo) {
      _tempoSpawn = 0;
      _gerarElementoNaPista();
    }

    _tempoHud += dt;
    if (_tempoHud >= 0.1) {
      _tempoHud = 0;
      hudTick.value++;
    }
  }

  /// Avança o relógio, a distância e a recuperação do tropeção.
  /// Separado do update() para poder ser testado sem correr o motor.
  void avancarTempo(double dt) {
    if (jogoTerminado) return;

    tempoRestante -= dt;
    distanciaPercorrida += velocidadeAtual * dt / pixeisPorMetro;

    // Recupera a velocidade aos poucos (de 30% até 100% em tempoRecuperacao)
    if (fatorVelocidade < 1) {
      fatorVelocidade = min(1.0, fatorVelocidade + (1 - fatorTropeco) * dt / tempoRecuperacao);
    }
    if (_tempoSalto > 0) _tempoSalto = max(0.0, _tempoSalto - dt);
    if (_tempoProtecao > 0) _tempoProtecao = max(0.0, _tempoProtecao - dt);

    _jogador.aSaltar = aSaltar;
    _jogador.aTropecar = aRecuperar;

    if (distanciaPercorrida >= nivel.distancia) {
      distanciaPercorrida = nivel.distancia;
      _terminar(chegouATempo: true);
    } else if (tempoRestante <= 0) {
      tempoRestante = 0;
      _terminar(chegouATempo: false);
    }
  }

  // ---------- Regras ----------

  /// Saltar evita os obstáculos baixos (poças, sebentas), mas não os altos.
  bool deveTropecar(TipoObstaculo tipo) {
    if (jogoTerminado || aRecuperar) return false;
    return !(tipo.saltavel && aSaltar);
  }

  void registarTropeco() {
    if (jogoTerminado || aRecuperar) return;
    tropecos++;
    fatorVelocidade = fatorTropeco;
    _tempoProtecao = tempoProtecao;
    _jogador.aTropecar = true;

    // Efeito visual e som do impacto (Elemento 3). Só com o jogo a correr:
    // nos testes unitários o jogo não está montado.
    if (isMounted) add(Impacto(position: _jogador.position.clone()));
    AudioJogo.tocar('colisao.wav');
  }

  /// [valor]: 1 para os créditos verdes, 5 para os dourados.
  void apanharMoeda([int valor = 1]) {
    if (jogoTerminado) return;
    moedasApanhadas += valor;
    AudioJogo.tocar('credito.wav');
  }

  void saltar() {
    if (jogoTerminado || aSaltar || paused) return;
    _tempoSalto = duracaoSalto;
    _jogador.aSaltar = true;
  }

  void mudarFaixa(int direcao) {
    if (jogoTerminado || paused) return;
    _faixaAtual = (_faixaAtual + direcao).clamp(0, 2);
    _atualizarPosicaoJogador();
  }

  void _terminar({required bool chegouATempo}) {
    jogoTerminado = true;
    resultado = ResultadoCorrida(
      nivel: nivel,
      chegouATempo: chegouATempo,
      tempoRestante: tempoRestante,
      distanciaPercorrida: distanciaPercorrida,
      moedas: moedasApanhadas,
      tropecos: tropecos,
      estrelas: chegouATempo ? nivel.calcularEstrelas(tempoRestante) : 0,
      pontos: chegouATempo
          ? nivel.calcularPontos(tempoRestante: tempoRestante, moedas: moedasApanhadas)
          : 0,
    );
    hudTick.value++;
    AudioJogo.pararMusica();
    AudioJogo.tocar(chegouATempo ? 'credito.wav' : 'game_over.wav');
    pauseEngine();
    if (hasLayout) overlays.add('FimOverlay');
    aoTerminarJogo(resultado!);
  }

  // ---------- Pista ----------

  void _gerarElementoNaPista() {
    if (size.x <= 0) return;
    // Nos últimos 15 m não aparecem obstáculos: deixa ver a porta da sala
    if (nivel.distancia - distanciaPercorrida < 15) return;

    final faixa = _random.nextInt(3);
    final x = centroDaFaixa(faixa);

    // 30% moeda ECTS, 70% obstáculo de um dos tipos deste nível
    if (_random.nextDouble() < 0.30) {
      add(MoedaEctsComponent.aleatoria(
        Vector2(x, -30),
        _random,
        probabilidadeDourada: melhorias.probabilidadeDourada,
      ));
    } else {
      final tipo = nivel.obstaculos[_random.nextInt(nivel.obstaculos.length)];
      add(ObstaculoComponent(tipo: tipo, faixa: faixa, posicaoInicial: Vector2(x, -40)));
    }
  }

  void _atualizarPosicaoJogador() {
    _jogador.position = Vector2(centroDaFaixa(_faixaAtual), posicaoYJogador);
  }

  // ---------- Controlos ----------

  /// Toque simples: metade esquerda/direita do ecrã muda de faixa.
  /// (onTapUp e não onTapDown, para não disparar ao começar um swipe)
  @override
  void onTapUp(TapUpEvent event) {
    mudarFaixa(event.localPosition.x < size.x / 2 ? -1 : 1);
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _arrasto = Vector2.zero();
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    _arrasto += event.localDelta;
  }

  /// Swipe: vertical para cima = saltar; horizontal = mudar de faixa.
  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    const minimo = 30.0;
    if (_arrasto.y.abs() > _arrasto.x.abs()) {
      if (_arrasto.y < -minimo) saltar();
    } else if (_arrasto.x.abs() > minimo) {
      mudarFaixa(_arrasto.x > 0 ? 1 : -1);
    }
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is! KeyDownEvent || jogoTerminado) return KeyEventResult.ignored;
    final tecla = event.logicalKey;

    if (tecla == LogicalKeyboardKey.arrowLeft || tecla == LogicalKeyboardKey.keyA) {
      mudarFaixa(-1);
    } else if (tecla == LogicalKeyboardKey.arrowRight || tecla == LogicalKeyboardKey.keyD) {
      mudarFaixa(1);
    } else if (tecla == LogicalKeyboardKey.arrowUp ||
        tecla == LogicalKeyboardKey.keyW ||
        tecla == LogicalKeyboardKey.space) {
      saltar();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // ---------- Pausa e reinício ----------

  void pausarJogo() {
    if (jogoTerminado || paused) return;
    pauseEngine();
    AudioJogo.pausarMusica();
    if (hasLayout) overlays.add('PausaOverlay');
  }

  void retomarJogo() {
    if (hasLayout) overlays.remove('PausaOverlay');
    resumeEngine();
    AudioJogo.retomarMusica();
  }

  @override
  void onRemove() {
    AudioJogo.pararMusica();
    super.onRemove();
  }

  void reiniciarPartida() {
    if (hasLayout) {
      overlays.remove('FimOverlay');
      overlays.remove('PausaOverlay');
    }
    children.whereType<ObstaculoComponent>().toList().forEach(remove);
    children.whereType<MoedaEctsComponent>().toList().forEach(remove);
    children.whereType<Impacto>().toList().forEach(remove);

    tempoRestante = tempoTotal;
    distanciaPercorrida = melhorias.metrosIniciais;
    moedasApanhadas = 0;
    tropecos = 0;
    fatorVelocidade = 1.0;
    resultado = null;
    _tempoSalto = 0;
    _tempoProtecao = 0;
    _tempoSpawn = 0;
    _faixaAtual = 1;
    _jogador
      ..aSaltar = false
      ..aTropecar = false;
    jogoTerminado = false;
    _atualizarPosicaoJogador();
    hudTick.value++;
    resumeEngine();
    AudioJogo.iniciarMusica();
  }
}
