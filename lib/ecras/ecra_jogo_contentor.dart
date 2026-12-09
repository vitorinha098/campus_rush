import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../jogo/audio_jogo.dart';
import '../jogo/campus_rush_game.dart';
import '../jogo/overlays/fim_de_jogo_overlay.dart';
import '../jogo/overlays/pausa_overlay.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import '../servicos/config_servico.dart';
import '../servicos/notificacoes_servico.dart';
import '../servicos/pontuacao_servico.dart';

class EcraJogoContentor extends StatefulWidget {
  const EcraJogoContentor({super.key});

  @override
  State<EcraJogoContentor> createState() => _EcraJogoContentorState();
}

class _EcraJogoContentorState extends State<EcraJogoContentor> {
  final PontuacaoServico _pontuacaoServico = PontuacaoServico();
  final NotificacoesServico _notificacoesServico = NotificacoesServico();
  final ConfigServico _configServico = ConfigServico();
  CampusRushGame? _game;
  bool _novoRecorde = false;
  bool _contaBloqueada = false;

  @override
  void initState() {
    super.initState();
    _carregarConfigECriarJogo();
  }

  /// Elemento 3: lê game_config/current no arranque (com valores por defeito
  /// se não houver rede ou o documento não existir).
  Future<void> _carregarConfigECriarJogo() async {
    // Elemento 3: uma conta bloqueada pelo admin não pode jogar.
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.data()?['isBlocked'] == true) {
          if (mounted) setState(() => _contaBloqueada = true);
          return;
        }
      } catch (e) {
        // Sem rede: deixa jogar (as Security Rules continuam a impedir
        // uma conta bloqueada de gravar pontuações).
      }
    }
    await AudioJogo.lerPreferencia(); // para o ícone do botão de som

    final ConfiguracaoJogoModelo config = await _configServico.lerConfiguracao();
    if (!mounted) return;
    setState(() {
      _game = CampusRushGame(
        config: config,
        aoTerminarJogo: _processarFimDeJogo,
      );
    });
  }

  Future<void> _processarFimDeJogo(int pontuacaoFinal, int faseAlcancada) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Obtém o username atual do Firestore
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final username = doc.data()?['username'] as String? ?? user.email ?? 'Estudante';

    final bateuRecorde = await _pontuacaoServico.guardarPontuacao(
      userId: user.uid,
      username: username,
      score: pontuacaoFinal,
      levelReached: faseAlcancada,
    );

    if (mounted) {
      setState(() => _novoRecorde = bateuRecorde);
      if (bateuRecorde) {
        _notificacoesServico.notificarNovoRecorde(context, pontuacaoFinal);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_contaBloqueada) {
      return Scaffold(
        appBar: AppBar(title: const Text('Conta bloqueada')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'A tua conta foi bloqueada por um administrador e não pode jogar.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final game = _game;
    if (game == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      body: Stack(
        children: [
          GameWidget<CampusRushGame>(
            game: game,
            overlayBuilderMap: {
              'PausaOverlay': (context, game) => PausaOverlay(game: game),
              'GameOverOverlay': (context, game) => FimDeJogoOverlay(
                game: game,
                novoRecorde: _novoRecorde,
              ),
            },
          ),
          // Botões de pausa e de som
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  IconButton.filled(
                    onPressed: () => game.pausarJogo(),
                    icon: const Icon(Icons.pause),
                    tooltip: 'Pausar',
                  ),
                  const SizedBox(width: 8),
                  // Elemento 3: ligar/desligar música e efeitos (fica guardado)
                  IconButton.filled(
                    onPressed: () async {
                      await AudioJogo.definirSom(!AudioJogo.somAtivo);
                      setState(() {});
                    },
                    icon: Icon(AudioJogo.somAtivo ? Icons.volume_up : Icons.volume_off),
                    tooltip: AudioJogo.somAtivo ? 'Desligar som' : 'Ligar som',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}