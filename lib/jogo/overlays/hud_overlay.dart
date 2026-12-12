import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/audio_provider.dart';
import '../audio_jogo.dart';
import '../campus_rush_game.dart';
import '../../tema.dart';

/// HUD por cima do jogo (overlay Flutter, requisito B5): pausa, nível,
/// relógio, moedas ECTS e barra de distância até à sala.
class HudOverlay extends StatelessWidget {
  final CampusRushGame game;

  const HudOverlay({super.key, required this.game});

  String _formatarTempo(double segundos) {
    final s = segundos.ceil();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: ValueListenableBuilder<int>(
          valueListenable: game.hudTick,
          builder: (context, _, __) {
            final poucoTempo = game.tempoRestante <= 10;
            final metrosEmFalta = (game.nivel.distancia - game.distanciaPercorrida).ceil();

            // mainAxisSize.min: o HUD só ocupa o topo, o resto do ecrã
            // continua a receber os toques/swipes do jogo
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton.filled(
                      onPressed: game.pausarJogo,
                      icon: const Icon(Icons.pause),
                      tooltip: 'Pausar',
                    ),
                    const SizedBox(width: 4),
                    // Som on/off: usa o AudioProvider (Elemento 1), por isso a
                    // escolha fica guardada e aparece igual nas Definições
                    IconButton.filled(
                      onPressed: () =>
                          context.read<AudioProvider>().definirTudo(!AudioJogo.somAtivo),
                      icon: Icon(AudioJogo.somAtivo ? Icons.volume_up : Icons.volume_off),
                      tooltip: AudioJogo.somAtivo ? 'Desligar som' : 'Ligar som',
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NÍVEL ${game.nivel.numero}',
                            style: estiloTitulo(tamanho: 10, cor: CoresPixel.amarelo),
                          ),
                          Text(
                            '${game.nivel.local} · ${game.nivel.aula}',
                            style: const TextStyle(fontSize: 14, color: CoresPixel.textoSuave),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    _Etiqueta(
                      icone: Icons.monetization_on,
                      cor: CoresPixel.amarelo,
                      texto: '${game.moedasApanhadas}',
                    ),
                    const SizedBox(width: 6),
                    _Etiqueta(
                      icone: Icons.timer,
                      cor: poucoTempo ? CoresPixel.laranja : CoresPixel.texto,
                      texto: _formatarTempo(game.tempoRestante),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Barra de distância até à porta da sala
                Row(
                  children: [
                    const Icon(Icons.directions_run, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: game.progresso,
                          minHeight: 10,
                          backgroundColor: CoresPixel.painel,
                          color: CoresPixel.ciano,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.meeting_room, size: 18),
                    const SizedBox(width: 4),
                    Text('${metrosEmFalta}m', style: estiloTitulo(tamanho: 9, cor: CoresPixel.texto)),
                  ],
                ),
                if (game.aRecuperar)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Tropeçaste! 🤕',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: CoresPixel.laranja, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String texto;

  const _Etiqueta({required this.icone, required this.cor, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CoresPixel.fundo.withValues(alpha: 0.85),
        border: Border.all(color: CoresPixel.painelClaro, width: 2),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, color: cor, size: 18),
          const SizedBox(width: 4),
          Text(texto, style: estiloTitulo(tamanho: 10, cor: cor)),
        ],
      ),
    );
  }
}
