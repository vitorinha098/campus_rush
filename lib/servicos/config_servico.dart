import 'package:cloud_firestore/cloud_firestore.dart';

import '../modelos/anuncio_modelo.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import '../modelos/pontuacao_modelo.dart';
import '../utils/regras_admin.dart';

/// Gestão do jogo pelo administrador: configuração remota, pontuações e anúncios.
class ConfigServico {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lê game_config/current no arranque do jogo. Se não houver rede, se o
  /// documento não existir ou tiver valores inválidos, usa a configuração por defeito.
  Future<ConfiguracaoJogoModelo> lerConfiguracao() async {
    try {
      final doc = await _firestore.collection('game_config').doc('current').get();
      if (doc.data() == null) return RegrasConfiguracao.porDefeito();
      return RegrasConfiguracao.sanitizar(ConfiguracaoJogoModelo.fromMap(doc.data()!));
    } catch (e) {
      return RegrasConfiguracao.porDefeito();
    }
  }

  /// Grava a nova configuração (só admins, garantido pelas Security Rules).
  Future<void> guardarConfiguracao(ConfiguracaoJogoModelo config) {
    return _firestore.collection('game_config').doc('current').set(config.toMap());
  }

  /// As melhores pontuações, para o admin remover as suspeitas (B8).
  Future<List<PontuacaoModelo>> obterMelhoresPontuacoes() async {
    final query = await _firestore
        .collection('scores')
        .orderBy('score', descending: true)
        .limit(20)
        .get();
    return query.docs.map((doc) => PontuacaoModelo.fromMap(doc.id, doc.data())).toList();
  }

  Future<void> apagarPontuacao(String id) {
    return _firestore.collection('scores').doc(id).delete();
  }

  /// Apaga todos os recordes da coleção scores. Devolve quantos apagou.
  Future<int> apagarRecordes() async {
    final query = await _firestore.collection('scores').get();
    for (final doc in query.docs) {
      await doc.reference.delete();
    }
    return query.docs.length;
  }

  /// Anúncio do administrador para todos os jogadores (RC6 b).
  Future<void> enviarAnuncio(String titulo, String mensagem) {
    return _firestore.collection('anuncios').add({
      'titulo': titulo,
      'mensagem': mensagem,
      'data': FieldValue.serverTimestamp(),
    });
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
