import 'package:cloud_firestore/cloud_firestore.dart';

import '../modelos/anuncio_modelo.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import '../modelos/pontuacao_modelo.dart';
import '../utils/regras_admin.dart';

/// Gestão do jogo pelo administrador: configuração remota, pontuações e anúncios.
class ConfigServico {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Documento partilhado entre o jogo (Elemento 2) e o painel de admin.
  static const String colecao = 'game_config';
  static const String documento = 'current';

  /// Lê game_config/current no arranque do jogo (B8). Se não houver rede, se o
  /// documento não existir ou tiver valores inválidos, usa a configuração por defeito.
  Future<ConfiguracaoJogoModelo> lerConfiguracao() async {
    try {
      final doc = await _firestore
          .collection(colecao)
          .doc(documento)
          .get()
          .timeout(const Duration(seconds: 5));
      if (doc.data() == null) return RegrasConfiguracao.porDefeito();
      return RegrasConfiguracao.sanitizar(ConfiguracaoJogoModelo.fromMap(doc.data()!));
    } catch (e) {
      return RegrasConfiguracao.porDefeito();
    }
  }

  /// Grava a nova configuração (só admins, garantido pelas Security Rules).
  Future<void> guardarConfiguracao(ConfiguracaoJogoModelo config) {
    return _firestore.collection(colecao).doc(documento).set(config.toMap());
  }

  /// As 20 melhores entradas da leaderboard, para o admin remover as
  /// suspeitas (B8). O id de cada entrada é o uid do jogador.
  Future<List<PontuacaoModelo>> obterMelhoresPontuacoes() async {
    final query = await _firestore
        .collection('leaderboard')
        .orderBy('score', descending: true)
        .limit(20)
        .get();
    return query.docs.map((doc) => PontuacaoModelo.fromMap(doc.id, doc.data())).toList();
  }

  /// Remove o recorde suspeito de um jogador: sai da leaderboard e perde os
  /// melhores resultados por nível (mantém os níveis desbloqueados e as moedas).
  /// Sem apagar os resultados do `progresso`, o total voltava na próxima corrida.
  Future<void> apagarPontuacao(String uid) {
    final lote = _firestore.batch();
    lote.delete(_firestore.collection('leaderboard').doc(uid));
    lote.set(
      _firestore.collection('progresso').doc(uid),
      {'niveis': FieldValue.delete()},
      SetOptions(merge: true),
    );
    return lote.commit();
  }

  /// Apaga todos os recordes (leaderboard, histórico e resultados por nível).
  /// Devolve quantos jogadores saíram da leaderboard.
  Future<int> apagarRecordes() async {
    final leaderboard = await _firestore.collection('leaderboard').get();
    for (final doc in leaderboard.docs) {
      await apagarPontuacao(doc.id);
    }
    final scores = await _firestore.collection('scores').get();
    for (final doc in scores.docs) {
      await doc.reference.delete();
    }
    return leaderboard.docs.length;
  }

  /// Anúncio do administrador para todos os jogadores (RC6 b):
  /// 1. fica na coleção `anuncios` (aviso dentro da app + ecrã de anúncios);
  /// 2. cria um pedido de notificação push "broadcast", enviado pelo
  ///    servidor de notificações (servidor_notificacoes/) a todos os
  ///    dispositivos, mesmo com a app fechada. Tocar abre /anuncios.
  Future<void> enviarAnuncio(String titulo, String mensagem, {required String adminUid}) {
    final lote = _firestore.batch();
    lote.set(_firestore.collection('anuncios').doc(), {
      'titulo': titulo,
      'mensagem': mensagem,
      'data': FieldValue.serverTimestamp(),
    });
    lote.set(_firestore.collection('pedidos_notificacao').doc(), {
      'tipo': 'broadcast',
      'titulo': '📢 $titulo',
      'corpo': mensagem,
      'rota': '/anuncios',
      'estado': 'pendente',
      'criadoPor': adminUid,
      'criadoEm': FieldValue.serverTimestamp(),
    });
    return lote.commit();
  }

  /// Todos os anúncios, do mais recente para o mais antigo.
  Future<List<AnuncioModelo>> obterAnuncios() async {
    final query = await _firestore
        .collection('anuncios')
        .orderBy('data', descending: true)
        .limit(30)
        .get();
    return query.docs.map((doc) => AnuncioModelo.fromMap(doc.id, doc.data())).toList();
  }

  /// O anúncio mais recente, em tempo real (para avisar os jogadores).
  Stream<AnuncioModelo?> streamUltimoAnuncio() {
    return _firestore
        .collection('anuncios')
        .orderBy('data', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : AnuncioModelo.fromMap(snap.docs.first.id, snap.docs.first.data()));
  }
}
