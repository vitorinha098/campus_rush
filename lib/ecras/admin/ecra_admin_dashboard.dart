import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../modelos/utilizador_modelo.dart';
import '../../servicos/utilizador_servico.dart';
import '../../utils/regras_admin.dart';
import 'guarda_admin.dart';

/// Ecrã 8 — Admin: Dashboard (3 métricas) e gestão de contas.
class EcraAdminDashboard extends StatelessWidget {
  const EcraAdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return GuardaAdmin(ecra: (admin) => PainelContas(admin: admin));
  }
}

class PainelContas extends StatefulWidget {
  final UtilizadorModelo admin;
  const PainelContas({super.key, required this.admin});

  @override
  State<PainelContas> createState() => _PainelContasState();
}

class _PainelContasState extends State<PainelContas> {
  final UtilizadorServico servico = UtilizadorServico();
  late Future<MetricasAdmin> metricas;
  late Future<List<UtilizadorModelo>> utilizadores;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  void carregarDados() {
    setState(() {
      metricas = servico.obterMetricas();
      utilizadores = servico.obterUtilizadores();
    });
  }

  Future<void> alternarBloqueio(UtilizadorModelo u) async {
    if (u.isBlocked) {
      await servico.desbloquearConta(u.uid);
    } else {
      await servico.bloquearConta(u.uid);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${u.username} ${u.isBlocked ? 'desbloqueado' : 'bloqueado'}')),
    );
    carregarDados();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin: Dashboard & Contas'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/menu')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: carregarDados),
          IconButton(icon: const Icon(Icons.settings), onPressed: () => context.go('/admin/jogo')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 3 métricas
          FutureBuilder<MetricasAdmin>(
            future: metricas,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Erro: ${snapshot.error}');
              }
              final m = snapshot.requireData;
              return Row(
                children: [
                  CartaoMetrica(titulo: 'Utilizadores', valor: m.totalUtilizadores, icone: Icons.people),
                  CartaoMetrica(titulo: 'Partidas', valor: m.totalPartidas, icone: Icons.sports_esports),
                  CartaoMetrica(titulo: 'Bloqueadas', valor: m.contasBloqueadas, icone: Icons.block),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text('Contas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          // Lista de contas
          FutureBuilder<List<UtilizadorModelo>>(
            future: utilizadores,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Text('Erro: ${snapshot.error}');
              }
              final lista = snapshot.requireData;
              return Column(
                children: [
                  for (final u in lista)
                    Card(
                      child: ListTile(
                        leading: Icon(u.isAdmin ? Icons.admin_panel_settings : Icons.person),
                        title: Text(u.username),
                        subtitle: Text(u.isBlocked ? '${u.email} (BLOQUEADA)' : u.email),
                        trailing: PermissoesAdmin.podeAlterarBloqueio(widget.admin, u)
                            ? ElevatedButton(
                                onPressed: () => alternarBloqueio(u),
                                child: Text(u.isBlocked ? 'Desbloquear' : 'Bloquear'),
                              )
                            : null,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class CartaoMetrica extends StatelessWidget {
  final String titulo;
  final int valor;
  final IconData icone;

  const CartaoMetrica({super.key, required this.titulo, required this.valor, required this.icone});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icone),
              Text('$valor', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(titulo),
            ],
          ),
        ),
      ),
    );
  }
}
