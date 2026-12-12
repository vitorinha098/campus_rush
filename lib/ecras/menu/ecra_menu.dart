import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/dialogos.dart';

class EcraMenu extends StatelessWidget {
  const EcraMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cores = Theme.of(context).colorScheme;
    final nome = auth.perfil?.username ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Rush'),
        actions: [
          IconButton(
            key: const Key('menu_logout'),
            tooltip: 'Terminar sessão',
            icon: const Icon(Icons.logout),
            onPressed: () => confirmarTerminarSessao(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.directions_run, size: 72, color: cores.primary),
                  const SizedBox(height: 16),
                  Text(
                    nome.isEmpty ? 'Olá!' : 'Olá, $nome!',
                    key: const Key('menu_saudacao'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Estás atrasado para a aula. Corre!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    key: const Key('menu_jogar'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: () => context.push('/niveis'),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Jogar'),
                  ),
                  const SizedBox(height: 12),
                  const _BotaoMenu(
                    chave: 'menu_campus',
                    icone: Icons.store_outlined,
                    texto: 'O Meu Campus',
                    rota: '/campus',
                  ),
                  const SizedBox(height: 12),
                  const _BotaoMenu(
                    chave: 'menu_leaderboard',
                    icone: Icons.emoji_events_outlined,
                    texto: 'Leaderboard',
                    rota: '/leaderboard',
                  ),
                  const SizedBox(height: 12),
                  const _BotaoMenu(
                    chave: 'menu_perfil',
                    icone: Icons.person_outline,
                    texto: 'Perfil',
                    rota: '/perfil',
                  ),
                  const SizedBox(height: 12),
                  const _BotaoMenu(
                    chave: 'menu_definicoes',
                    icone: Icons.settings_outlined,
                    texto: 'Definições',
                    rota: '/definicoes',
                  ),
                  // Só os administradores veem este botão.
                  // A proteção real da rota está no redirect do router.
                  if (auth.isAdmin) ...[
                    const SizedBox(height: 12),
                    const _BotaoMenu(
                      chave: 'menu_admin',
                      icone: Icons.admin_panel_settings_outlined,
                      texto: 'Painel de administração',
                      rota: '/admin/dashboard',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotaoMenu extends StatelessWidget {
  const _BotaoMenu({
    required this.chave,
    required this.icone,
    required this.texto,
    required this.rota,
  });

  final String chave;
  final IconData icone;
  final String texto;
  final String rota;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      key: Key(chave),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      // push mantém o menu "por baixo", por isso o ecrã seguinte
      // tem seta de voltar automática.
      onPressed: () => context.push(rota),
      icon: Icon(icone),
      label: Text(texto),
    );
  }
}