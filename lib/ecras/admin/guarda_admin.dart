import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../modelos/utilizador_modelo.dart';
import '../../servicos/utilizador_servico.dart';
import '../../utils/regras_admin.dart';

/// Protege os ecrãs de admin: carrega o utilizador atual com um FutureBuilder
/// e só mostra o ecrã se for admin. (A 1ª proteção é o redirect do go_router.)
class GuardaAdmin extends StatelessWidget {
  final Widget Function(UtilizadorModelo admin) ecra;

  const GuardaAdmin({super.key, required this.ecra});

  Future<UtilizadorModelo?> carregarUtilizador() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return UtilizadorServico().obterUtilizador(user.uid);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UtilizadorModelo?>(
      future: carregarUtilizador(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final utilizador = snapshot.data;
        if (!PermissoesAdmin.podeAcederAdmin(utilizador)) {
          return Scaffold(
            appBar: AppBar(title: const Text('Acesso restrito')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock, size: 64),
                  const SizedBox(height: 16),
                  const Text('Esta área é só para administradores.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/menu'),
                    child: const Text('Voltar ao Menu'),
                  ),
                ],
              ),
            ),
          );
        }
        return ecra(utilizador!);
      },
    );
  }
}
