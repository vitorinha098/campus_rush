import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../modelos/pontuacao_modelo.dart';
import '../servicos/pontuacao_servico.dart';
import '../tema.dart';

class EcraLeaderboard extends StatefulWidget {
  const EcraLeaderboard({super.key});

  @override
  State<EcraLeaderboard> createState() => _EcraLeaderboardState();
}

class _EcraLeaderboardState extends State<EcraLeaderboard> {
  final PontuacaoServico _pontuacaoServico = PontuacaoServico();
  StreamSubscription<List<PontuacaoModelo>>? _subscricao;

  List<PontuacaoModelo>? _top10;
  Object? _erro;
  int? _posicaoPessoal;

  String get _uidAtual => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _subscrever();
  }

  /// Escuta o Top 10 em tempo real (RC5) e, sempre que muda,
  /// recalcula a posição do próprio jogador (B7).
  void _subscrever() {
    _subscricao?.cancel();
    _subscricao = _pontuacaoServico.streamTop10().listen(
      (lista) {
        setState(() {
          _top10 = lista;
          _erro = null;
        });
        _carregarPosicao();
      },
      onError: (Object e) => setState(() => _erro = e),
    );
  }

  Future<void> _carregarPosicao() async {
    if (_uidAtual.isEmpty) return;
    try {
      final pos = await _pontuacaoServico.obterPosicaoGlobal(_uidAtual);
      if (mounted) setState(() => _posicaoPessoal = pos);
    } catch (_) {
      // Sem rede: mantém a última posição conhecida
    }
  }

  @override
  void dispose() {
    _subscricao?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard Global'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Cartão com a posição relativa do jogador
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: CoresPixel.ciano),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.emoji_events, color: CoresPixel.amarelo, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'A Tua Posição Global:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Text(
                  _posicaoPessoal != null ? '#$_posicaoPessoal' : 'Sem registo',
                  style: estiloTitulo(tamanho: 14, cor: Theme.of(context).colorScheme.primary),
                ),
              ],
            ),
          ),

          // Lista em tempo real do Top 10
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _subscrever();
                await _carregarPosicao();
              },
              child: _construirLista(),
            ),
          ),
        ],
      ),
    );
  }

  /// Estados de carregamento, erro e vazio tratados (RC9).
  /// Os estados usam ListView para o pull-to-refresh funcionar sempre.
  Widget _construirLista() {
    if (_erro != null) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Icon(Icons.wifi_off, size: 48, color: Colors.white54),
          SizedBox(height: 12),
          Center(child: Text('Não foi possível carregar a leaderboard.')),
          Center(child: Text('Puxa para baixo para tentar de novo.')),
        ],
      );
    }

    final lista = _top10;
    if (lista == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (lista.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Center(child: Text('Ainda não existem pontuações registadas.')),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final item = lista[index];
        final isProprio = item.userId == _uidAtual && _uidAtual.isNotEmpty;
        final posicao = index + 1;

        return Card(
          color: isProprio
              ? CoresPixel.azul.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
            side: BorderSide(
              color: isProprio ? CoresPixel.ciano : CoresPixel.painelClaro,
              width: 2,
            ),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _corMedalha(posicao),
              child: Text(
                '$posicao',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            title: Text(
              item.username,
              style: TextStyle(
                fontWeight: isProprio ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: Text('Chegou ao nível ${item.levelReached}'),
            trailing: Text(
              '${item.score} pts',
              style: estiloTitulo(tamanho: 10, cor: Theme.of(context).colorScheme.secondary),
            ),
          ),
        );
      },
    );
  }

  Color _corMedalha(int posicao) {
    switch (posicao) {
      case 1:
        return CoresPixel.amarelo;
      case 2:
        return Colors.grey.shade300;
      case 3:
        return Colors.brown.shade300;
      default:
        return CoresPixel.ciano;
    }
  }
}