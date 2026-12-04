import 'package:cloud_firestore/cloud_firestore.dart';
import '../modelos/pontuacao_modelo.dart';

/// Estrutura no Firestore:
/// - `scores/{id}`         → uma entrada por partida (histórico do perfil)
/// - `leaderboard/{uid}`   → UMA entrada por jogador, com a melhor pontuação
///                            (assim o Top 10 mostra 10 jogadores diferentes)
/// - `pedidos_notificacao` → pedidos lidos pelo servidor de notificações (RC6/B9)
class PontuacaoServico {
  final FirebaseFirestore _firestore;

  PontuacaoServico({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _scores => _firestore.collection('scores');
  CollectionReference<Map<String, dynamic>> get _leaderboard =>
      _firestore.collection('leaderboard');

  /// Grava a partida e devolve `true` se for um novo recorde pessoal.
  Future<bool> guardarPontuacao({
    required String userId,
    required String username,
    required int score,
    required int levelReached,
  }) async {
    final agora = DateTime.now();
    final partida = PontuacaoModelo(
      id: '',
      userId: userId,
      username: username,
      score: score,
      levelReached: levelReached,
      timestamp: agora,
    );

    // 1. Histórico: guarda sempre a partida
    await _scores.add(partida.toMap());

    // 2. Leaderboard: só atualiza se bateu o recorde pessoal
    final melhorAnterior = await obterMelhorPontuacaoUtilizador(userId);
    if (score <= melhorAnterior) return false;

    await _leaderboard.doc(userId).set(partida.toMap());

    // 3. B9: avisar quem foi ultrapassado ("alguém bateu o teu recorde").
    // Se isto falhar, o recorde já ficou gravado: não deve contar como erro.
    try {
      await _pedirNotificacoesUltrapassados(
        userId: userId,
        username: username,
        melhorAnterior: melhorAnterior,
        novoScore: score,
      );
    } catch (_) {}
    return true;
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
        'corpo': '$username fez $novoScore pts e passou-te na leaderboard.',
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
