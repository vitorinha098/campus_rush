import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../jogo/componentes/colecionavel.dart';

/// Ecrã 10 — Sobre o Jogo: regras, controlos, fases e equipa.
class EcraSobre extends StatelessWidget {
  const EcraSobre({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre o Jogo'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/menu')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: theme.colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('Campus Rush',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimary)),
                  Text('Versão 1.0.0 — Projeto PM 2026',
                      style: TextStyle(color: theme.colorScheme.onPrimary)),
                ],
              ),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.flag),
              title: Text('Objetivo'),
              subtitle: Text('Estás atrasado para o exame! Corre pelo campus, desvia-te dos '
                  'obstáculos e apanha créditos ECTS para fazeres a maior pontuação.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.touch_app),
              title: Text('Controlos'),
              subtitle: Text('Toca no lado esquerdo ou direito do ecrã para mudar de faixa. '
                  'No computador usa as setas ou as teclas A e D.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.trending_up),
              title: Text('Fases'),
              subtitle: Text('1. Pátio — velocidade normal\n'
                  '2. Corredores (250 pontos) — +35% velocidade\n'
                  '3. Anfiteatro (600 pontos) — +70% velocidade'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.stars),
              title: const Text('Pontuação'),
              subtitle: Text('Ganhas pontos enquanto sobrevives.\n'
                  'Crédito ECTS verde: +${Colecionavel.valorNormal} pontos\n'
                  'Crédito dourado (raro): +${Colecionavel.valorDourado} pontos'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.warning),
              title: Text('Obstáculos'),
              subtitle: Text('Pilhas de livros, cadeiras e poças de água. '
                  'Cada colisão tira uma vida. Sem vidas, é Game Over.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.groups),
              title: Text('Equipa'),
              subtitle: Text('Elemento 1 — Autenticação, Menu, Definições e Estudante\n'
                  'Elemento 2 — Perfil, Leaderboard, Loop de jogo e Overlays\n'
                  'Elemento 3 — Administração, Obstáculos, Colisões e Áudio'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.palette),
              title: Text('Créditos dos recursos'),
              subtitle: Text('Sprites dos obstáculos, créditos ECTS e impacto, efeitos '
                  'sonoros e música: feitos pela equipa (Elemento 3).\n'
                  'Obstáculos, gerador e colisões adaptados do exemplo '
                  '"Chuva de Meteoros" das aulas de PROGMOB.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.code),
              title: Text('Tecnologias'),
              subtitle: Text('Flutter, Flame, flame_audio, go_router e Firebase.'),
            ),
          ),
        ],
      ),
    );
  }
}
