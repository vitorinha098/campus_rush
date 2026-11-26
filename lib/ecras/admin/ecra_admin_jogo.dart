import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../modelos/configuracao_jogo_modelo.dart';
import '../../servicos/config_servico.dart';
import '../../utils/regras_admin.dart';
import 'guarda_admin.dart';

/// Ecrã 9 — Admin: Gestão de Jogo (editar game_config/current e apagar recordes).
class EcraAdminJogo extends StatelessWidget {
  const EcraAdminJogo({super.key});

  @override
  Widget build(BuildContext context) {
    return GuardaAdmin(ecra: (admin) => const FormularioConfiguracao());
  }
}

class FormularioConfiguracao extends StatefulWidget {
  const FormularioConfiguracao({super.key});

  @override
  State<FormularioConfiguracao> createState() => _FormularioConfiguracaoState();
}

class _FormularioConfiguracaoState extends State<FormularioConfiguracao> {
  final ConfigServico servico = ConfigServico();

  // Dois formulários: um para a configuração e outro para confirmar o apagar
  final _formKey = GlobalKey<FormState>();
  final _formApagarKey = GlobalKey<FormState>();

  final vidasController = TextEditingController();
  final velocidadeController = TextEditingController();
  final intervaloController = TextEditingController();
  final confirmarController = TextEditingController();

  bool aCarregar = true;

  @override
  void initState() {
    super.initState();
    carregarConfiguracao();
  }

  Future<void> carregarConfiguracao() async {
    final config = await servico.lerConfiguracao();
    vidasController.text = '${config.initialLives}';
    velocidadeController.text = '${config.baseSpeed}';
    intervaloController.text = '${config.spawnRate}';
    setState(() => aCarregar = false);
  }

  void mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> gravar() async {
    if (!_formKey.currentState!.validate()) return;

    final config = ConfiguracaoJogoModelo(
      initialLives: int.parse(vidasController.text),
      baseSpeed: double.parse(velocidadeController.text),
      spawnRate: double.parse(intervaloController.text),
    );
    try {
      await servico.guardarConfiguracao(config);
      mostrarMensagem('Configuração gravada! Aplica-se na próxima partida.');
    } catch (e) {
      mostrarMensagem('Erro ao gravar: $e');
    }
  }

  Future<void> apagarRecordes() async {
    if (!_formApagarKey.currentState!.validate()) return;
    try {
      final n = await servico.apagarRecordes();
      confirmarController.clear();
      mostrarMensagem('$n recordes apagados.');
    } catch (e) {
      mostrarMensagem('Erro ao apagar: $e');
    }
  }

  @override
  void dispose() {
    vidasController.dispose();
    velocidadeController.dispose();
    intervaloController.dispose();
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Configuração do jogo',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: vidasController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Vidas iniciais (1 a 10)'),
                            validator: RegrasConfiguracao.validarVidas,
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
                                labelText: 'Segundos entre obstáculos (0.4 a 3.0)'),
                            validator: RegrasConfiguracao.validarIntervalo,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(onPressed: gravar, child: const Text('Gravar')),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formApagarKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Apagar recordes',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text('Apaga todas as pontuações da Leaderboard. Não dá para desfazer.'),
                          TextFormField(
                            controller: confirmarController,
                            decoration: const InputDecoration(labelText: 'Escreve APAGAR para confirmar'),
                            validator: (value) {
                              if (value != 'APAGAR') {
                                return 'Tens de escrever APAGAR';
                              }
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
                ),
              ],
            ),
    );
  }
}
