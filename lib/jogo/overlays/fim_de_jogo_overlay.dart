import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../campus_rush_game.dart';
import '../niveis.dart';
import '../../tema.dart';

/// Ecrã de fim de corrida: "Chegaste a tempo!" (estrelas e pontos) ou
/// "Chegaste atrasado!" (falta marcada). Permite repetir sem sair da app (B3).
class FimDeJogoOverlay extends StatelessWidget {
  final CampusRushGame game;
  final bool novoRecorde;

  /// null quando não há nível seguinte (último nível).
  final VoidCallback? aoProximoNivel;

  const FimDeJogoOverlay({
    super.key,
    required this.game,
    this.novoRecorde = false,
    this.aoProximoNivel,
  });

  @override
  Widget build(BuildContext context) {
    final r = game.resultado;
    if (r == null) return const SizedBox.shrink();

    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      child: Center(
        child: SingleChildScrollView(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: r.chegouATempo ? _vitoria(context, r) : _derrota(context, r),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _vitoria(BuildContext context, ResultadoCorrida r) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.meeting_room, size: 56, color: CoresPixel.verde),
        const SizedBox(height: 8),
        Text(
          'Chegaste a tempo! 🎉',
          textAlign: TextAlign.center,
          style: estiloTitulo(tamanho: 15, cor: CoresPixel.verdeClaro),
        ),
        Text(r.nivel.aula, style: const TextStyle(color: CoresPixel.textoSuave)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (i) => Icon(
              i < r.estrelas ? Icons.star : Icons.star_border,
              color: CoresPixel.amarelo,
              size: 40,
            ),
          ),
        ),
        if (novoRecorde) ...[
          const SizedBox(height: 8),
          const _Distintivo(texto: 'NOVO RECORDE NESTE NÍVEL!'),
        ],
        const SizedBox(height: 12),
        Text(
          '${r.pontos} pts',
          style: estiloTitulo(tamanho: 26, cor: CoresPixel.ciano),
        ),
        Text(
          'Sobraram ${r.tempoRestante.ceil()} s · ${r.tropecos} tropeções',
          style: const TextStyle(color: CoresPixel.textoSuave),
        ),
        const SizedBox(height: 10),
        _MoedasGanhas(moedas: r.moedas),
        const SizedBox(height: 20),
        if (aoProximoNivel != null)
          _BotaoPrincipal(
            texto: 'Próximo Nível',
            icone: Icons.arrow_forward,
            aoCarregar: aoProximoNivel!,
          ),
        if (aoProximoNivel == null)
          const Text(
            'Completaste todos os níveis! 🎓',
            style: TextStyle(color: CoresPixel.amarelo, fontWeight: FontWeight.bold),
          ),
        const SizedBox(height: 8),
        _botoesSecundarios(context),
      ],
    );
  }

  Widget _derrota(BuildContext context, ResultadoCorrida r) {
    final percentagem = (r.distanciaPercorrida / r.nivel.distancia * 100).round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.alarm_off, size: 56, color: CoresPixel.laranja),
        const SizedBox(height: 8),
        Text(
          'Chegaste atrasado!',
          textAlign: TextAlign.center,
          style: estiloTitulo(tamanho: 15, cor: CoresPixel.laranja),
        ),
        const Text('Falta marcada. 😬', style: TextStyle(color: CoresPixel.textoSuave)),
        const SizedBox(height: 16),
        Text(
          'Fizeste $percentagem% do caminho',
          style: const TextStyle(fontSize: 18, color: CoresPixel.ciano),
        ),
        Text('${r.tropecos} tropeções', style: const TextStyle(color: CoresPixel.textoSuave)),
        const SizedBox(height: 10),
        _MoedasGanhas(moedas: r.moedas),
        const SizedBox(height: 20),
        _BotaoPrincipal(texto: 'Tentar de Novo', icone: Icons.refresh, aoCarregar: game.reiniciarPartida),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go('/niveis'),
          child: const Text('Escolher Nível'),
        ),
      ],
    );
  }

  Widget _botoesSecundarios(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton.icon(
          onPressed: game.reiniciarPartida,
          icon: const Icon(Icons.refresh),
          label: const Text('Repetir'),
        ),
        TextButton.icon(
          onPressed: () => context.go('/niveis'),
          icon: const Icon(Icons.grid_view),
          label: const Text('Níveis'),
        ),
      ],
    );
  }
}

class _Distintivo extends StatelessWidget {
  final String texto;
  const _Distintivo({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: CoresPixel.amarelo.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: CoresPixel.amarelo),
      ),
      child: Text(
        texto,
        style: const TextStyle(color: CoresPixel.amarelo, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

class _MoedasGanhas extends StatelessWidget {
  final int moedas;
  const _MoedasGanhas({required this.moedas});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: CoresPixel.amarelo.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: CoresPixel.amarelo, size: 20),
          const SizedBox(width: 6),
          Text(
            'Moedas ECTS: +$moedas',
            style: const TextStyle(color: CoresPixel.amarelo, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _BotaoPrincipal extends StatelessWidget {
  final String texto;
  final IconData icone;
  final VoidCallback aoCarregar;

  const _BotaoPrincipal({required this.texto, required this.icone, required this.aoCarregar});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: aoCarregar,
        icon: Icon(icone),
        label: Text(texto),
      ),
    );
  }
}
