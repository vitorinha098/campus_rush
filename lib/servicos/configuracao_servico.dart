import 'package:cloud_firestore/cloud_firestore.dart';
import '../modelos/configuracao_jogo_modelo.dart';

/// Lê os parâmetros do jogo que o Administrador pode alterar remotamente (B8).
///
/// Documento partilhado com o painel de admin (Elemento 3): `config/jogo`
/// Campos: initialLives (int), baseSpeed (num), spawnRate (num).
class ConfiguracaoServico {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String caminhoDocumento = 'config/jogo';

  /// Valores usados se não houver rede ou se o documento ainda não existir.
  static final ConfiguracaoJogoModelo valoresPorDefeito =
      ConfiguracaoJogoModelo(initialLives: 3, baseSpeed: 200.0, spawnRate: 1.2);

  Future<ConfiguracaoJogoModelo> obterConfiguracao() async {
    try {
      final doc = await _firestore
          .doc(caminhoDocumento)
          .get()
          .timeout(const Duration(seconds: 5));
      final dados = doc.data();
      if (dados == null) return valoresPorDefeito;
      return ConfiguracaoJogoModelo.fromMap(dados);
    } catch (_) {
      // Sem rede (RC9): o jogo continua com os valores por defeito
      return valoresPorDefeito;
    }
  }
}
