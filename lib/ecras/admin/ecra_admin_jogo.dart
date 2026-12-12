import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../modelos/configuracao_jogo_modelo.dart';
import '../../modelos/pontuacao_modelo.dart';
import '../../modelos/utilizador_modelo.dart';
import '../../servicos/config_servico.dart';
import '../../utils/regras_admin.dart';
import 'guarda_admin.dart';

/// Ecrã 9 — Admin: Gestão de Jogo.
/// Configuração remota (game_config/current), pontuações suspeitas,
/// anúncio para todos os jogadores e apagar todos os recordes.
class EcraAdminJogo extends StatelessWidget {
  const EcraAdminJogo({super.key});

  @override
  Widget build(BuildContext context) {
    return GuardaAdmin(ecra: (admin) => GestaoJogo(admin: admin));
  }
}

class GestaoJogo extends StatefulWidget {
  final UtilizadorModelo admin;
  const GestaoJogo({super.key, required this.admin});

  @override
  State<GestaoJogo> createState() => _GestaoJogoState();
}

class _GestaoJogoState extends State<GestaoJogo> {
  final ConfigServico servico = ConfigServico();

  // Um formulário para cada ação (Aula 7: Form + GlobalKey<FormState>)
  final _formConfigKey = GlobalKey<FormState>();
  final _formAnuncioKey = GlobalKey<FormState>();
  final _formApagarKey = GlobalKey<FormState>();

  final tempoExtraController = TextEditingController();
  final velocidadeController = TextEditingController();
  final intervaloController = TextEditingController();
  final tituloController = TextEditingController();
  final mensagemController = TextEditingController();
  final confirmarController = TextEditingController();

  bool aCarregar = true;
  late Future<List<PontuacaoModelo>> pontuacoes;

  @override
  void initState() {
    super.initState();
    pontuacoes = servico.obterMelhoresPontuacoes();
    carregarConfiguracao();
  }

  Future<void> carregarConfiguracao() async {
    final config = await servico.lerConfiguracao();
    tempoExtraController.text = '${config.tempoExtra}';
    velocidadeController.text = '${config.baseSpeed}';
    intervaloController.text = '${config.spawnRate}';
    setState(() => aCarregar = false);
  }

  void recarregarPontuacoes() {
    setState(() => pontuacoes = servico.obterMelhoresPontuacoes());
  }

  void mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> gravarConfiguracao() async {
    if (!_formConfigKey.currentState!.validate()) return;

    final config = ConfiguracaoJogoModelo(
      baseSpeed: double.parse(velocidadeController.text),
      spawnRate: double.parse(intervaloController.text),
      tempoExtra: double.parse(tempoExtraController.text),
    );
    try {
      await servico.guardarConfiguracao(config);
      mostrarMensagem('Configuração gravada! Aplica-se na próxima corrida.');
    } catch (e) {
      mostrarMensagem('Erro ao gravar: $e');
    }
  }

  Future<void> apagarPontuacao(PontuacaoModelo p) async {
    try {
      await servico.apagarPontuacao(p.id);
      mostrarMensagem('Recordes de ${p.username} removidos.');
      recarregarPontuacoes();
    } catch (e) {
      mostrarMensagem('Erro ao remover: $e');
    }
  }

  Future<void> enviarAnuncio() async {
    if (!_formAnuncioKey.currentState!.validate()) return;
    try {
      await servico.enviarAnuncio(
        tituloController.text.trim(),
        mensagemController.text.trim(),
        adminUid: widget.admin.uid,
      );
      tituloController.clear();
      mensagemController.clear();
      mostrarMensagem('Anúncio enviado a todos os jogadores (na app e por notificação push).');
    } catch (e) {
      mostrarMensagem('Erro ao enviar: $e');
    }
  }

  Future<void> apagarRecordes() async {
    if (!_formApagarKey.currentState!.validate()) return;
    try {
      final n = await servico.apagarRecordes();
      confirmarController.clear();
      mostrarMensagem('Recordes de $n jogadores apagados.');
      recarregarPontuacoes();
    } catch (e) {
      mostrarMensagem('Erro ao apagar: $e');
    }
  }

  String? campoObrigatorio(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
    return null;
  }

  @override
  void dispose() {
    tempoExtraController.dispose();
    velocidadeController.dispose();
    intervaloController.dispose();
    tituloController.dispose();
    mensagemController.dispose();
    confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin: Gestão de Jogo'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/dashboard'),
        ),
      ),
      body: aCarregar
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ------------------------------------------- configuração remota
                Seccao(
                  titulo: 'Configuração do jogo',
                  child: Form(
                    key: _formConfigKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: tempoExtraController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Segundos extra em todos os níveis (0 a 60)'),
                          validator: RegrasConfiguracao.validarTempoExtra,
                        ),
                        TextFormField(
                          controller: velocidadeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Velocidade base (100 a 600)'),
                          validator: RegrasConfiguracao.validarVelocidade,
                        ),
                        TextFormField(
                          controller: intervaloController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Segundos entre obstáculos (0.4 a 3.0; 1.2 = normal)'),
                          validator: RegrasConfiguracao.validarIntervalo,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: gravarConfiguracao, child: const Text('Gravar')),
                      ],
                    ),
                  ),
                ),

                // ------------------------------------------- pontuações suspeitas
                Seccao(
                  titulo: 'Leaderboard (remover suspeitas)',
                  child: FutureBuilder<List<PontuacaoModelo>>(
                    future: pontuacoes,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Text('Erro: ${snapshot.error}');
                      }
                      final lista = snapshot.requireData;
                      if (lista.isEmpty) {
                        return const Text('Ainda não há pontuações.');
                      }
                      return Column(
                        children: [
                          for (final p in lista)
                            ListTile(
                              leading: const Icon(Icons.emoji_events),
                              title: Text('${p.username} — ${p.score} pontos'),
                              subtitle: Text('Chegou ao nível ${p.levelReached}'),
                              trailing: IconButton(
                                tooltip: 'Remover pontuação suspeita',
                                icon: const Icon(Icons.delete),
                                onPressed: () => apagarPontuacao(p),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),

                // ------------------------------------------- anúncio para todos
                Seccao(
                  titulo: 'Enviar anúncio a todos',
                  child: Form(
                    key: _formAnuncioKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: tituloController,
                          decoration: const InputDecoration(labelText: 'Título'),
                          validator: campoObrigatorio,
                        ),
                        TextFormField(
                          controller: mensagemController,
                          decoration: const InputDecoration(labelText: 'Mensagem'),
                          validator: campoObrigatorio,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: enviarAnuncio, child: const Text('Enviar')),
                      ],
                    ),
                  ),
                ),

                // ------------------------------------------- apagar todos
                Seccao(
                  titulo: 'Apagar todos os recordes',
                  child: Form(
                    key: _formApagarKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Limpa a Leaderboard, o histórico e os recordes por nível '
                            'de todos os jogadores. Não dá para desfazer.'),
                        TextFormField(
                          controller: confirmarController,
                          decoration: const InputDecoration(labelText: 'Escreve APAGAR para confirmar'),
                          validator: (value) {
                            if (value != 'APAGAR') return 'Tens de escrever APAGAR';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: apagarRecordes,
                          child: const Text('Apagar todos os recordes'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Card com título, usado para separar as secções do ecrã.
class Seccao extends StatelessWidget {
  final String titulo;
  final Widget child;

  const Seccao({super.key, required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
