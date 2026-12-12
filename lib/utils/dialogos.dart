import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

/// Pergunta se o utilizador quer mesmo sair e, se sim, termina a sessão.
/// O router deteta que já não há sessão e leva sozinho para /login.
Future<void> confirmarTerminarSessao(BuildContext context) async {
  final auth = context.read<AuthProvider>();

  final confirmou = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Terminar sessão'),
      content: const Text('Tens a certeza de que queres sair?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('confirmar_logout'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Sair'),
        ),
      ],
    ),
  );

  if (confirmou == true) {
    await auth.logout();
  }
}