import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../jogo/campus_rush_game.dart';
import '../jogo/niveis.dart';
import '../jogo/overlays/fim_de_jogo_overlay.dart';
import '../jogo/overlays/hud_overlay.dart';
import '../jogo/overlays/pausa_overlay.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import '../jogo/audio_jogo.dart';
import '../servicos/config_servico.dart';
import '../servicos/notificacoes_servico.dart';
import '../servicos/pontuacao_servico.dart';

/// Ecrã que contém o jogo Flame de um nível (rota `/jogar/:nivel`).
class EcraJogoContentor extends StatefulWidget {
  final int numeroNivel;

  const EcraJogoContentor({super.key, required this.numeroNivel});

  @override
  State<EcraJogoContentor> createState() => _EcraJogoContentorState();
}

class _EcraJogoContentorState extends State<EcraJogoContentor> {
  final PontuacaoServico _pontuacaoServico = PontuacaoServico();
  final NotificacoesServico _notificacoesServico = NotificacoesServico();

  /// A configuração vem do Firestore (B8), por isso o jogo só é criado
  /// depois de ela chegar.
  late final Future<ConfiguracaoJogoModelo?> _configFuture;
  CampusRushGame? _game;
  bool _novoRecorde = false;

  NivelModelo get _nivel => nivelPorNumero(widget.numeroNivel);

  @override
  void initState() {
    super.initState();
    _configFuture = _prepararJogo();
  }

  /// Verifica se a conta está bloqueada (Elemento 3) e lê a configuração
  /// remota game_config/current (B8). Devolve null se a conta estiver bloqueada.
  Future<ConfiguracaoJogoModelo?> _prepararJogo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.data()?['isBlocked'] == true) return null;
      } catch (_) {
        // Sem rede: deixa jogar (as Security Rules impedem uma conta
        // bloqueada de gravar resultados).
      }
    }
    await AudioJogo.lerPreferencia(); // para o ícone do botão de som
    return ConfigServico().lerConfiguracao();
  }

  CampusRushGame _criarJogo(ConfiguracaoJogoModelo config) {
    return _game ??= CampusRushGame(
      config: config,
      nivel: _nivel,
      aoTerminarJogo: _processarFimDeJogo,
    );
  }

  Future<void> _processarFimDeJogo(ResultadoCorrida resultado) async {
    // Limpa o aviso da corrida anterior (senão "Repetir" mostrava
    // "NOVO RECORDE" na corrida seguinte antes de o resultado chegar)
    if (mounted) setState(() => _novoRecorde = false);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _avisar('Inicia sessão para guardar o teu progresso.');
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final username = doc.data()?['username'] as String? ?? user.email ?? 'Estudante';

      final recorde = await _pontuacaoServico.registarResultado(
        userId: user.uid,
        username: username,
        resultado: resultado,
      );

      if (!mounted) return;
      setState(() => _novoRecorde = recorde);
      if (recorde) _notificacoesServico.notificarNovoRecorde(context, resultado.pontos);
    } catch (e) {
      // Sem rede ou recusado pelas regras do Firestore (RC9): avisar
      debugPrint('Erro ao guardar resultado: $e');
      _avisar('Não foi possível guardar o resultado. Verifica a ligação à internet.');
    }
  }

  void _avisar(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    final temProximo = _nivel.numero < niveis.length;

    return Scaffold(
      body: FutureBuilder<ConfiguracaoJogoModelo?>(
        future: _configFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data == null) {
            return _ContaBloqueada(aoVoltar: () => context.go('/menu'));
          }
          return GameWidget<CampusRushGame>(
            game: _criarJogo(snapshot.data!),
            initialActiveOverlays: const ['HudOverlay'],
            overlayBuilderMap: {
              'HudOverlay': (context, game) => HudOverlay(game: game),
              'PausaOverlay': (context, game) => PausaOverlay(game: game),
              'FimOverlay': (context, game) => FimDeJogoOverlay(
                    game: game,
                    novoRecorde: _novoRecorde,
                    aoProximoNivel: temProximo
                        ? () => context.go('/jogar/${_nivel.numero + 1}')
                        : null,
                  ),
            },
          );
        },
      ),
    );
  }
}

/// Mostrado quando o administrador bloqueou a conta (RC4).
class _ContaBloqueada extends StatelessWidget {
  final VoidCallback aoVoltar;
  const _ContaBloqueada({required this.aoVoltar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.block, size: 56),
            const SizedBox(height: 16),
            const Text(
              'A tua conta foi bloqueada por um administrador e não pode jogar.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: aoVoltar, child: const Text('Voltar')),
          ],
        ),
      ),
    );
  }
}
