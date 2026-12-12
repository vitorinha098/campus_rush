import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../modelos/melhorias_modelo.dart';
import '../modelos/progresso_modelo.dart';
import '../servicos/pontuacao_servico.dart';
import '../tema.dart';

/// Loja "O Meu Campus": gastar os créditos ECTS apanhados nas corridas em
/// melhorias de 4 edifícios, que dão vantagens na corrida (ideia do docente).
class EcraCampus extends StatelessWidget {
  const EcraCampus({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('O MEU CAMPUS'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/menu'),
        ),
      ),
      body: uid == null
          ? const Center(child: Text('Inicia sessão para usar a loja.'))
          : StreamBuilder<ProgressoModelo>(
              stream: PontuacaoServico().streamProgresso(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Sem ligação: não foi possível carregar a loja.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _Loja(uid: uid, progresso: snapshot.data!);
              },
            ),
    );
  }
}

class _Loja extends StatelessWidget {
  final String uid;
  final ProgressoModelo progresso;

  const _Loja({required this.uid, required this.progresso});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Icon(Icons.monetization_on, color: CoresPixel.amarelo, size: 36),
                const SizedBox(height: 8),
                Text('${progresso.moedasEcts} ECTS', style: estiloTitulo(tamanho: 18)),
                const SizedBox(height: 6),
                const Text(
                  'Apanha créditos nas corridas e melhora o teu campus.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final e in Edificio.values)
          _CartaoEdificio(
            edificio: e,
            nivel: progresso.melhorias.nivel(e),
            podeComprar: progresso.melhorias.podeComprar(e, progresso.moedasEcts),
            aoComprar: () => _comprar(context, e),
          ),
      ],
    );
  }

  Future<void> _comprar(BuildContext context, Edificio e) async {
    final mensagens = ScaffoldMessenger.of(context);
    try {
      final erro = await PontuacaoServico().comprarMelhoria(uid, e);
      mensagens.showSnackBar(SnackBar(
        content: Text(erro ?? '${e.icone} ${e.nome} melhorada!'),
      ));
    } catch (_) {
      mensagens.showSnackBar(const SnackBar(
        content: Text('Não foi possível comprar. Verifica a ligação à internet.'),
      ));
    }
  }
}

class _CartaoEdificio extends StatelessWidget {
  final Edificio edificio;
  final int nivel;
  final bool podeComprar;
  final VoidCallback aoComprar;

  const _CartaoEdificio({
    required this.edificio,
    required this.nivel,
    required this.podeComprar,
    required this.aoComprar,
  });

  @override
  Widget build(BuildContext context) {
    final preco = Edificio.precoProximoNivel(nivel);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(edificio.icone, style: const TextStyle(fontSize: 34)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(edificio.nome, style: estiloTitulo(tamanho: 11)),
                  const SizedBox(height: 4),
                  Text(edificio.efeito),
                  const SizedBox(height: 6),
                  // Nível atual: 3 quadrados, cheios até ao nível comprado
                  Row(
                    children: List.generate(
                      Edificio.nivelMaximo,
                      (i) => Container(
                        width: 18,
                        height: 10,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: i < nivel ? CoresPixel.verde : Colors.transparent,
                          border: Border.all(color: CoresPixel.painelClaro, width: 2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            preco == null
                ? Text('MÁX.', style: estiloTitulo(tamanho: 9, cor: CoresPixel.verde))
                : ElevatedButton(
                    onPressed: podeComprar ? aoComprar : null,
                    child: Text('$preco'),
                  ),
          ],
        ),
      ),
    );
  }
}
