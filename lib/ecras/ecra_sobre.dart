import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../jogo/campus_rush_game.dart';
import '../jogo/componentes/moeda_ects.dart';
import '../jogo/niveis.dart';
import '../tema.dart';

/// Ecrã 10 — Sobre o Jogo: regras, controlos, níveis, equipa e créditos (B10).
class EcraSobre extends StatelessWidget {
  const EcraSobre({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SOBRE'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/menu')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: CoresPixel.azul,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('CAMPUS RUSH', style: estiloTitulo(tamanho: 20, cor: CoresPixel.amarelo)),
                  const SizedBox(height: 8),
                  const Text('Versão 1.0.0 — Projeto PM 2026'),
                ],
              ),
            ),
          ),
          const _Seccao(
            icone: Icons.flag,
            titulo: 'Objetivo',
            texto: 'Estás atrasado para a aula! Corre pelo campus e chega à porta da sala '
                'antes de o tempo acabar. Se o relógio chegar a zero: falta marcada.',
          ),
          const _Seccao(
            icone: Icons.touch_app,
            titulo: 'Controlos',
            texto: 'Swipe ou toque à esquerda/direita: mudar de faixa.\n'
                'Swipe para cima: saltar.\n'
                'No computador: setas ou A/D para mudar de faixa; seta cima, W ou espaço para saltar.',
          ),
          _Seccao(
            icone: Icons.warning,
            titulo: 'Obstáculos',
            texto: 'Tropeçar abranda-te para ${(CampusRushGame.fatorTropeco * 100).round()}% '
                'da velocidade durante uns segundos.\n'
                'Poças e pilhas de livros: dá para saltar por cima.\n'
                'Sinais, cadeiras, carrinhos e colegas distraídos: só mudando de faixa.',
          ),
          const _Seccao(
            icone: Icons.monetization_on,
            titulo: 'Créditos ECTS',
            texto: 'Verde: +${MoedaEctsComponent.valorNormal} ECTS. '
                'Dourado (raro): +${MoedaEctsComponent.valorDourado} ECTS.\n'
                'Cada ECTS vale ${CampusRushGame.pontosPorMoeda} pontos e fica no teu saldo.',
          ),
          const _Seccao(
            icone: Icons.store,
            titulo: 'O Meu Campus',
            texto: 'Gasta os ECTS na loja para melhorar 4 edifícios (3 níveis cada):\n'
                '📚 Biblioteca: +3 s por nível · 👟 Ginásio: recuperas mais depressa\n'
                '🏠 Residência: começas mais perto · ☕ Cafetaria: mais créditos dourados',
          ),
          _Seccao(
            icone: Icons.stars,
            titulo: 'Níveis e estrelas',
            texto: '${[
              for (final n in niveis)
                '${n.numero}. ${n.local} — ${n.aula} '
                    '(${n.distancia.toInt()} m em ${n.tempoLimite.toInt()} s)',
            ].join('\n')}\n\n'
                'Estrelas pelo tempo que sobra: 3 (30% ou mais), 2 (15% ou mais), 1.\n'
                'Pontos = 100 × nível + 10 × segundos que sobram + 15 × ECTS.',
          ),
          const _Seccao(
            icone: Icons.groups,
            titulo: 'Equipa',
            texto: 'Elemento 1 — Autenticação, Menu e Definições\n'
                'Elemento 2 — Motor do jogo, níveis, Perfil, Leaderboard e Notificações\n'
                'Elemento 3 — Administração, Anúncios, Áudio e Security Rules',
          ),
          const _Seccao(
            icone: Icons.palette,
            titulo: 'Créditos dos recursos',
            texto: 'Estudante, colega, poça, sinal, carrinho, porta e cenários: '
                'pixel art feita pelo grupo (Elemento 2), gerada pelo script '
                'ferramentas/gerar_sprites.py.\n'
                'Livros, cadeira, créditos ECTS e efeito de impacto: pixel art feita pelo '
                'grupo (Elemento 3), adaptada do exemplo "Chuva de Meteoros" (Aula 8).\n'
                'Música e efeitos sonoros: feitos pelo grupo (Elemento 3).\n'
                'Paleta "Sweetie 16" de GrafxKid (uso livre).\n'
                'Letras "Press Start 2P" (CodeMan38) e "Pixelify Sans" (Stefie Justprince): '
                'SIL Open Font License 1.1.',
          ),
          const _Seccao(
            icone: Icons.code,
            titulo: 'Tecnologias',
            texto: 'Flutter, Flame, flame_audio, go_router, Provider e Firebase '
                '(Auth, Firestore, Cloud Messaging).',
          ),
        ],
      ),
    );
  }
}

class _Seccao extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String texto;

  const _Seccao({required this.icone, required this.titulo, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone, color: CoresPixel.amarelo),
        title: Text(titulo,
            style: estiloTitulo(tamanho: 10, cor: Theme.of(context).colorScheme.primary)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(texto, style: const TextStyle(fontSize: 15)),
        ),
      ),
    );
  }
}
