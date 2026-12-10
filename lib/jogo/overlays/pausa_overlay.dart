import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../campus_rush_game.dart';
import '../../tema.dart';

class PausaOverlay extends StatelessWidget {
  final CampusRushGame game;

  const PausaOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pause_circle_filled, size: 56, color: CoresPixel.ciano),
                  const SizedBox(height: 12),
                  Text('PAUSA', style: estiloTitulo(tamanho: 18, cor: CoresPixel.amarelo)),
                  const SizedBox(height: 8),
                  Text(
                    textAlign: TextAlign.center,
                    '${game.nivel.local} · faltam ${(game.nivel.distancia - game.distanciaPercorrida).ceil()} m e ${game.tempoRestante.ceil()} s',
                    style: const TextStyle(color: CoresPixel.textoSuave),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: CoresPixel.verde),
                      onPressed: () => game.retomarJogo(),
                      icon: const Icon(Icons.play_arrow, color: CoresPixel.texto),
                      label: const Text('Retomar', style: TextStyle(color: CoresPixel.texto)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        game.resumeEngine();
                        context.go('/niveis');
                      },
                      icon: const Icon(Icons.exit_to_app),
                      label: const Text('Sair para os Níveis'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}