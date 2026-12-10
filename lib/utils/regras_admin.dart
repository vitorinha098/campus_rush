import '../modelos/configuracao_jogo_modelo.dart';
import '../modelos/utilizador_modelo.dart';

/// Regras usadas no painel de administração (sem Firebase, para poderem
/// ser testadas com `flutter test`).
///
/// Os validadores seguem o padrão do `validator` dos formulários (Aula 7):
/// devolvem `null` se o valor é válido, ou a mensagem de erro.
class RegrasConfiguracao {
  // Segundos extra dados em todos os níveis da "Corrida para a Aula"
  static const double tempoExtraMin = 0;
  static const double tempoExtraMax = 60;
  static const double velocidadeMin = 100;
  static const double velocidadeMax = 600;
  static const double intervaloMin = 0.4; // segundos entre obstáculos (1.2 = normal)
  static const double intervaloMax = 3.0;

  static String? validarTempoExtra(String? value) {
    final n = double.tryParse(value ?? '');
    if (n == null) return 'Escreve um número';
    if (n < tempoExtraMin || n > tempoExtraMax) {
      return 'Entre ${tempoExtraMin.toInt()} e ${tempoExtraMax.toInt()} segundos';
    }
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
    return validarTempoExtra('${c.tempoExtra}') == null &&
        validarVelocidade('${c.baseSpeed}') == null &&
        validarIntervalo('${c.spawnRate}') == null;
  }

  static ConfiguracaoJogoModelo porDefeito() {
    return const ConfiguracaoJogoModelo(baseSpeed: 200, spawnRate: 1.2, tempoExtra: 0);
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
