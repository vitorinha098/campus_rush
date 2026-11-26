import 'package:cloud_firestore/cloud_firestore.dart';
import '../modelos/configuracao_jogo_modelo.dart';
import '../utils/regras_admin.dart';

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

  /// Apaga todos os recordes da coleção scores. Devolve quantos apagou.
  Future<int> apagarRecordes() async {
    final query = await _firestore.collection('scores').get();
    for (final doc in query.docs) {
      await doc.reference.delete();
    }
    return query.docs.length;
  }
}
