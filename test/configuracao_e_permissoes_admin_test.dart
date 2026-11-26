import 'package:campus_rush/modelos/configuracao_jogo_modelo.dart';
import 'package:campus_rush/modelos/utilizador_modelo.dart';
import 'package:campus_rush/utils/regras_admin.dart';
import 'package:flutter_test/flutter_test.dart';

UtilizadorModelo criarUtilizador(String uid, {String role = 'player', bool bloqueado = false}) {
  return UtilizadorModelo(
    uid: uid,
    email: '$uid@campus.pt',
    username: uid,
    role: role,
    isBlocked: bloqueado,
    createdAt: DateTime(2026, 11, 1),
  );
}

void main() {
  group('Testes Unitários - Configuração e Permissões Admin (Elemento 3)', () {
    // Teste 1: Regras de configuração do jogo (game_config/current)
    test('Validadores da configuração aceitam valores certos e rejeitam errados', () {
      // valores válidos -> validator devolve null
      expect(RegrasConfiguracao.validarVidas('3'), isNull);
      expect(RegrasConfiguracao.validarVelocidade('250'), isNull);
      expect(RegrasConfiguracao.validarIntervalo('1.2'), isNull);

      // valores inválidos -> validator devolve a mensagem de erro
      expect(RegrasConfiguracao.validarVidas('0'), isNotNull);
      expect(RegrasConfiguracao.validarVidas('abc'), isNotNull);
      expect(RegrasConfiguracao.validarVelocidade('50'), isNotNull);
      expect(RegrasConfiguracao.validarIntervalo('5'), isNotNull);

      // uma configuração inválida nunca chega ao jogo: usa a por defeito
      final invalida = ConfiguracaoJogoModelo(initialLives: 0, baseSpeed: 50, spawnRate: 5);
      final usada = RegrasConfiguracao.sanitizar(invalida);
      expect(usada.initialLives, 3);
      expect(usada.baseSpeed, 200);
      expect(usada.spawnRate, 1.2);
    });

    // Teste 2: Permissões de administrador
    test('Só admins entram no painel e não podem bloquear a si próprios nem outros admins', () {
      final admin = criarUtilizador('admin1', role: 'admin');
      final outroAdmin = criarUtilizador('admin2', role: 'admin');
      final adminBloqueado = criarUtilizador('admin3', role: 'admin', bloqueado: true);
      final jogador = criarUtilizador('player1');

      expect(PermissoesAdmin.podeAcederAdmin(admin), isTrue);
      expect(PermissoesAdmin.podeAcederAdmin(jogador), isFalse);
      expect(PermissoesAdmin.podeAcederAdmin(adminBloqueado), isFalse);
      expect(PermissoesAdmin.podeAcederAdmin(null), isFalse);

      expect(PermissoesAdmin.podeAlterarBloqueio(admin, jogador), isTrue);
      expect(PermissoesAdmin.podeAlterarBloqueio(admin, admin), isFalse);
      expect(PermissoesAdmin.podeAlterarBloqueio(admin, outroAdmin), isFalse);
      expect(PermissoesAdmin.podeAlterarBloqueio(jogador, admin), isFalse);
    });
  });
}
