import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/audio_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/dialogos.dart';

class EcraDefinicoes extends StatelessWidget {
  const EcraDefinicoes({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();
    final audio = context.watch<AudioProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Definições'),
        leading: BackButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/menu'),
        ),
      ),
      body: ListView(
        children: [
          const _Seccao('Aspeto'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<ThemeMode>(
              key: const Key('definicoes_tema'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Claro'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Escuro'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('Sistema'),
                ),
              ],
              selected: {tema.mode},
              onSelectionChanged: (escolha) => tema.definir(escolha.first),
            ),
          ),
          const _Seccao('Som'),
          SwitchListTile(
            key: const Key('definicoes_musica'),
            secondary: const Icon(Icons.music_note),
            title: const Text('Música de fundo'),
            value: audio.musicaAtiva,
            onChanged: audio.definirMusica,
          ),
          SwitchListTile(
            key: const Key('definicoes_efeitos'),
            secondary: const Icon(Icons.volume_up),
            title: const Text('Efeitos sonoros'),
            value: audio.efeitosAtivos,
            onChanged: audio.definirEfeitos,
          ),
          const _Seccao('Geral'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Sobre o jogo'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/sobre'),
          ),
          ListTile(
            key: const Key('definicoes_logout'),
            leading: const Icon(Icons.logout),
            title: const Text('Terminar sessão'),
            onTap: () => confirmarTerminarSessao(context),
          ),
        ],
      ),
    );
  }
}

class _Seccao extends StatelessWidget {
  const _Seccao(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        titulo,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}