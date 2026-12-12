import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../jogo/niveis.dart';
import '../modelos/progresso_modelo.dart';
import '../servicos/pontuacao_servico.dart';
import '../tema.dart';

/// Escolha do nível. Os níveis desbloqueiam-se um a um e mostram as
/// estrelas e o melhor resultado (progresso guardado no Firestore, B7).
class EcraNiveis extends StatelessWidget {
  const EcraNiveis({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Corrida para a Aula'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/menu'),
        ),
      ),
      body: uid == null
          // Sem sessão: pode jogar o nível 1, mas o progresso não é guardado
          ? const _ListaNiveis(progresso: ProgressoModelo(), semSessao: true)
          : StreamBuilder<ProgressoModelo>(
              stream: PontuacaoServico().streamProgresso(uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const _ListaNiveis(progresso: ProgressoModelo(), erro: true);
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _ListaNiveis(progresso: snapshot.data!);
              },
            ),
    );
  }
}

class _ListaNiveis extends StatelessWidget {
  final ProgressoModelo progresso;
  final bool semSessao;
  final bool erro;

  const _ListaNiveis({required this.progresso, this.semSessao = false, this.erro = false});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (semSessao || erro)
          Card(
            color: Colors.orange.withValues(alpha: 0.2),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                semSessao
                    ? 'Não tens sessão iniciada: o progresso não vai ser guardado.'
                    : 'Sem ligação: não foi possível carregar o teu progresso.',
              ),
            ),
          ),
        _Resumo(progresso: progresso),
        const SizedBox(height: 12),
        for (final nivel in niveis)
          _CartaoNivel(
            nivel: nivel,
            desbloqueado: progresso.estaDesbloqueado(nivel.numero),
            estrelas: progresso.estrelasDoNivel(nivel.numero),
            melhor: progresso.melhorDoNivel(nivel.numero),
          ),
      ],
    );
  }
}

class _Resumo extends StatelessWidget {
  final ProgressoModelo progresso;
  const _Resumo({required this.progresso});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Indicador(icone: Icons.star, cor: CoresPixel.amarelo, texto: '${progresso.totalEstrelas}/15'),
        _Indicador(
          icone: Icons.monetization_on,
          cor: CoresPixel.amarelo,
          texto: '${progresso.moedasEcts} ECTS',
        ),
        _Indicador(
          icone: Icons.emoji_events,
          cor: CoresPixel.ciano,
          texto: '${progresso.pontuacaoTotal} pts',
        ),
      ],
    );
  }
}

class _Indicador extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String texto;
  const _Indicador({required this.icone, required this.cor, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, color: cor),
        const SizedBox(width: 4),
        Text(texto, style: estiloTitulo(tamanho: 9)),
      ],
    );
  }
}

class _CartaoNivel extends StatelessWidget {
  final NivelModelo nivel;
  final bool desbloqueado;
  final int estrelas;
  final int melhor;

  const _CartaoNivel({
    required this.nivel,
    required this.desbloqueado,
    required this.estrelas,
    required this.melhor,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: desbloqueado ? 1 : 0.45,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: desbloqueado ? CoresPixel.azul : CoresPixel.painelClaro,
              border: Border.all(color: CoresPixel.fundo, width: 3),
            ),
            child: desbloqueado
                ? Text('${nivel.numero}', style: estiloTitulo(tamanho: 16, cor: CoresPixel.texto))
                : const Icon(Icons.lock),
          ),
          title: Text(nivel.local, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            '${nivel.aula}\n${nivel.distancia.toInt()} m em ${nivel.tempoLimite.toInt()} s'
            '${melhor > 0 ? ' · melhor: $melhor pts' : ''}',
          ),
          isThreeLine: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              3,
              (i) => Icon(
                i < estrelas ? Icons.star : Icons.star_border,
                color: CoresPixel.amarelo,
                size: 20,
              ),
            ),
          ),
          onTap: desbloqueado
              ? () => context.go('/jogar/${nivel.numero}')
              : () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Completa o nível ${nivel.numero - 1} primeiro.')),
                  ),
        ),
      ),
    );
  }
}
