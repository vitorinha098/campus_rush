import '../modelos/configuracao_jogo_modelo.dart';
import '../modelos/utilizador_modelo.dart';

/// Regras usadas no painel de administração (sem Firebase, para poderem
/// ser testadas com `flutter test`).
///
/// Os validadores seguem o padrão do `validator` dos formulários (Aula 7):
/// devolvem `null` se o valor é válido, ou a mensagem de erro.
class RegrasConfiguracao {
  static const int vidasMin = 1;
  static const int vidasMax = 10;
  static const double velocidadeMin = 100;
  static const double velocidadeMax = 600;
  static const double intervaloMin = 0.4; // segundos entre obstáculos
  static const double intervaloMax = 3.0;

  static String? validarVidas(String? value) {
    final n = int.tryParse(value ?? '');
    if (n == null) return 'Escreve um número inteiro';
    if (n < vidasMin || n > vidasMax) return 'Entre $vidasMin e $vidasMax';
    return null;
  }

  static String? validarVelocidade(String? value) {
    final n = double.tryParse(value ?? '');
    if (n == null) return 'Escreve um número';
    if (n < velocidadeMin || n > velocidadeMax) {
      return 'Entre ${velocidadeMin.toInt()} e ${velocidadeMax.toInt()}';
    }
    return null;
  }

  static String? validarIntervalo(String? value) {
    final n = double.tryParse(value ?? '');
    if (n == null) return 'Escreve um número (ex: 1.2)';
    if (n < intervaloMin || n > intervaloMax) return 'Entre $intervaloMin e $intervaloMax segundos';
    return null;
  }

  static bool eValida(ConfiguracaoJogoModelo c) {
    return validarVidas('${c.initialLives}') == null &&
        validarVelocidade('${c.baseSpeed}') == null &&
        validarIntervalo('${c.spawnRate}') == null;
  }

  static ConfiguracaoJogoModelo porDefeito() {
    return ConfiguracaoJogoModelo(initialLives: 3, baseSpeed: 200, spawnRate: 1.2);
  }

  /// Se a configuração lida do Firestore for inválida, o jogo usa a por defeito.
  static ConfiguracaoJogoModelo sanitizar(ConfiguracaoJogoModelo? c) {
    if (c == null || !eValida(c)) return porDefeito();
    return c;
  }
}

class PermissoesAdmin {
  /// Só administradores não bloqueados entram nas rotas /admin/...
  static bool podeAcederAdmin(UtilizadorModelo? u) {
    return u != null && u.isAdmin && !u.isBlocked;
  }

  /// Um admin pode mudar o perfil (player <-> admin) de outra conta, nunca o seu.
  static bool podeAlterarPerfil(UtilizadorModelo? admin, UtilizadorModelo alvo) {
    return podeAcederAdmin(admin) && admin!.uid != alvo.uid;
  }

  /// Um admin pode bloquear jogadores, mas nunca a si próprio nem outro admin.
  static bool podeAlterarBloqueio(UtilizadorModelo? admin, UtilizadorModelo alvo) {
    if (!podeAcederAdmin(admin)) return false;
    if (admin!.uid == alvo.uid) return false;
    if (alvo.isAdmin) return false;
    return true;
  }
}

/// Indicador "registos na última semana" (RC4 do enunciado).
int contarRegistosRecentes(List<UtilizadorModelo> utilizadores, DateTime agora) {
  final limite = agora.subtract(const Duration(days: 7));
  return utilizadores.where((u) => u.createdAt.isAfter(limite)).length;
}
