import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../jogo/campus_rush_game.dart';
import '../jogo/overlays/fim_de_jogo_overlay.dart';
import '../jogo/overlays/pausa_overlay.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import '../servicos/configuracao_servico.dart';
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

  /// A configuração vem do Firestore (B8), por isso o jogo só é criado
  /// depois de ela chegar.
  late final Future<ConfiguracaoJogoModelo> _configFuture;
  CampusRushGame? _game;
  bool _novoRecorde = false;

  @override
  void initState() {
    super.initState();
    _configFuture = ConfiguracaoServico().obterConfiguracao();
  }

  CampusRushGame _criarJogo(ConfiguracaoJogoModelo config) {
    return _game ??= CampusRushGame(
      config: config,
      aoTerminarJogo: _processarFimDeJogo,
    );
  }

  Future<void> _processarFimDeJogo(int pontuacaoFinal, int faseAlcancada) async {
    // Limpa o aviso da partida anterior (senão "Jogar Novamente" mostrava
    // "NOVO RECORDE" na partida seguinte antes de o resultado chegar)
    if (mounted) setState(() => _novoRecorde = false);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final username = doc.data()?['username'] as String? ?? user.email ?? 'Estudante';

      final bateuRecorde = await _pontuacaoServico.guardarPontuacao(
        userId: user.uid,
        username: username,
        score: pontuacaoFinal,
        levelReached: faseAlcancada,
      );

      if (!mounted) return;
      setState(() => _novoRecorde = bateuRecorde);
      if (bateuRecorde) {
        _notificacoesServico.notificarNovoRecorde(context, pontuacaoFinal);
      }
    } catch (_) {
      // Sem rede ou erro no servidor (RC9): avisar em vez de falhar em silêncio
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível guardar a pontuação. Verifica a ligação à internet.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<ConfiguracaoJogoModelo>(
        future: _configFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final game = _criarJogo(snapshot.data!);

          return Stack(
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
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton.filled(
                      onPressed: game.pausarJogo,
                      icon: const Icon(Icons.pause),
                      tooltip: 'Pausar',
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
