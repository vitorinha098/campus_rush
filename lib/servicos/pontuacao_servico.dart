import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../jogo/niveis.dart';
import '../modelos/melhorias_modelo.dart';
import '../modelos/pontuacao_modelo.dart';
import '../modelos/progresso_modelo.dart';

/// Estrutura no Firestore:
/// - `scores/{id}`         → uma entrada por corrida (histórico do perfil)
/// - `progresso/{uid}`     → níveis, estrelas e moedas ECTS do jogador
/// - `leaderboard/{uid}`   → UMA entrada por jogador com o total de pontos
///                            (assim o Top 10 mostra 10 jogadores diferentes)
/// - `pedidos_notificacao` → pedidos lidos pelo servidor de notificações (RC6/B9)
class PontuacaoServico {
  final FirebaseFirestore _firestore;

  PontuacaoServico({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _scores => _firestore.collection('scores');
  CollectionReference<Map<String, dynamic>> get _leaderboard =>
      _firestore.collection('leaderboard');
  CollectionReference<Map<String, dynamic>> get _progresso => _firestore.collection('progresso');

  /// Grava o resultado de uma corrida e devolve `true` se for um novo
  /// recorde pessoal NESSE nível.
  ///
  /// 1. `scores`      → histórico (todas as corridas, mesmo as perdidas)
  /// 2. `progresso`   → estrelas, melhor pontuação por nível, nível
  ///                    desbloqueado e saldo de moedas ECTS
  /// 3. `leaderboard` → total = soma do melhor de cada nível
  Future<bool> registarResultado({
    required String userId,
    required String username,
    required ResultadoCorrida resultado,
  }) async {
    final n = resultado.nivel.numero;
    final agora = DateTime.now();

    // 1. Histórico
    await _scores.add(PontuacaoModelo(
      id: '',
      userId: userId,
      username: username,
      score: resultado.pontos,
      levelReached: n,
      concluido: resultado.chegouATempo,
      estrelas: resultado.estrelas,
      timestamp: agora,
    ).toMap());

    // 2. Progresso
    final docProgresso = _progresso.doc(userId);
    final atual = ProgressoModelo.fromMap((await docProgresso.get()).data());
    final melhorAnterior = atual.melhorDoNivel(n);
    final novoRecorde = resultado.chegouATempo && resultado.pontos > melhorAnterior;

    // As moedas contam sempre, mesmo chegando atrasado
    final alteracoes = <String, dynamic>{
      'moedasEcts': FieldValue.increment(resultado.moedas),
    };
    if (resultado.chegouATempo) {
      alteracoes['niveis'] = {
        '$n': ResultadoNivel(
          estrelas: max(resultado.estrelas, atual.estrelasDoNivel(n)),
          melhor: max(resultado.pontos, melhorAnterior),
        ).toMap(),
      };
      alteracoes['desbloqueado'] = max(atual.desbloqueado, min(n + 1, niveis.length));
    }
    // merge: true junta o nível novo aos que já lá estavam
    await docProgresso.set(alteracoes, SetOptions(merge: true));

    if (!novoRecorde) return false;

    // 3. Leaderboard (só muda quando o total sobe)
    final totalAnterior = atual.pontuacaoTotal;
    final novoTotal = totalAnterior - melhorAnterior + resultado.pontos;
    final nivelMaisAlto = atual.niveis.keys.fold(n, (a, b) => max(a, b));

    await _leaderboard.doc(userId).set(PontuacaoModelo(
      id: userId,
      userId: userId,
      username: username,
      score: novoTotal,
      levelReached: nivelMaisAlto,
      timestamp: agora,
    ).toMap());

    // 4. B9: avisar quem foi ultrapassado ("alguém bateu o teu recorde").
    // Se isto falhar, o recorde já ficou gravado: não deve contar como erro.
    try {
      await _pedirNotificacoesUltrapassados(
        userId: userId,
        username: username,
        melhorAnterior: totalAnterior,
        novoScore: novoTotal,
      );
    } catch (_) {}
    return true;
  }

  /// Progresso atual (lido uma vez, no início de cada corrida).
  Future<ProgressoModelo> obterProgresso(String userId) async {
    final doc = await _progresso.doc(userId).get();
    return ProgressoModelo.fromMap(doc.data());
  }

  /// Loja "O Meu Campus": sobe o [edificio] um nível e desconta o preço do
  /// saldo de ECTS. Usa uma transação para o saldo nunca ficar negativo,
  /// mesmo que se carregue duas vezes seguidas no botão.
  /// Devolve null se correu bem, ou a mensagem de erro a mostrar.
  Future<String?> comprarMelhoria(String userId, Edificio edificio) async {
    final doc = _progresso.doc(userId);
    return _firestore.runTransaction<String?>((tx) async {
      final atual = ProgressoModelo.fromMap((await tx.get(doc)).data());
      final nivel = atual.melhorias.nivel(edificio);
      final preco = Edificio.precoProximoNivel(nivel);

      if (preco == null) return '${edificio.nome} já está no nível máximo.';
      if (atual.moedasEcts < preco) return 'Faltam ${preco - atual.moedasEcts} ECTS.';

      tx.set(
        doc,
        {
          'moedasEcts': atual.moedasEcts - preco,
          'melhorias': {edificio.name: nivel + 1},
        },
        SetOptions(merge: true),
      );
      return null;
    });
  }

  /// Progresso do jogador em tempo real (ecrã de níveis e loja).
  Stream<ProgressoModelo> streamProgresso(String userId) {
    return _progresso
        .doc(userId)
        .snapshots()
        .map((doc) => ProgressoModelo.fromMap(doc.data()));
  }

  /// Procura os jogadores cuja melhor pontuação ficou entre o recorde antigo
  /// e o novo, e cria um pedido de notificação para cada um (máx. 5).
  Future<void> _pedirNotificacoesUltrapassados({
    required String userId,
    required String username,
    required int melhorAnterior,
    required int novoScore,
  }) async {
    final ultrapassados = await _leaderboard
        .where('score', isGreaterThanOrEqualTo: melhorAnterior)
        .where('score', isLessThan: novoScore)
        .orderBy('score', descending: true)
        .limit(5)
        .get();

    final lote = _firestore.batch();
    for (final doc in ultrapassados.docs) {
      if (doc.id == userId) continue;
      lote.set(_firestore.collection('pedidos_notificacao').doc(), {
        'tipo': 'recorde_ultrapassado',
        'destinatarioUid': doc.id,
        'titulo': 'Foste ultrapassado! 🏃',
        'corpo': '$username chegou aos $novoScore pts e passou-te na leaderboard.',
        'rota': '/leaderboard',
        'estado': 'pendente',
        'criadoPor': userId,
        'criadoEm': FieldValue.serverTimestamp(),
      });
    }
    await lote.commit();
  }

  /// Top 10 global em tempo real (10 jogadores diferentes).
  Stream<List<PontuacaoModelo>> streamTop10() {
    return _leaderboard
        .orderBy('score', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PontuacaoModelo.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Posição global do jogador = n.º de jogadores com mais pontos + 1.
  /// Usa uma agregação count(): lê 1 valor em vez de toda a coleção.
  Future<int?> obterPosicaoGlobal(String userId) async {
    final melhor = await obterMelhorPontuacaoUtilizador(userId);
    if (melhor == 0) return null; // ainda não jogou

    final acima = await _leaderboard.where('score', isGreaterThan: melhor).count().get();
    return (acima.count ?? 0) + 1;
  }

  /// Histórico de partidas de um utilizador (as 20 mais recentes).
  /// Nota: precisa de um índice composto (userId + timestamp). Na primeira
  /// execução o Firestore mostra no erro um link que cria o índice.
  Stream<List<PontuacaoModelo>> streamHistoricoUtilizador(String userId) {
    return _scores
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PontuacaoModelo.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Melhor pontuação atual do jogador (0 se nunca jogou).
  Future<int> obterMelhorPontuacaoUtilizador(String userId) async {
    final doc = await _leaderboard.doc(userId).get();
    return (doc.data()?['score'] as num?)?.toInt() ?? 0;
  }
}
