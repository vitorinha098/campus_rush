import 'package:campus_rush/jogo/componentes/gerador_aleatorio.dart';
import 'package:campus_rush/modelos/configuracao_jogo_modelo.dart';
import 'package:campus_rush/modelos/utilizador_modelo.dart';
import 'package:campus_rush/utils/regras_admin.dart';
import 'package:flutter_test/flutter_test.dart';

UtilizadorModelo criarUtilizador(String uid,
    {String role = 'player', bool bloqueado = false, DateTime? criadoEm}) {
  return UtilizadorModelo(
    uid: uid,
    email: '$uid@campus.pt',
    username: uid,
    role: role,
    isBlocked: bloqueado,
    createdAt: criadoEm ?? DateTime(2026, 11, 1),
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

      // nas fases 2 e 3 os objetos aparecem mais vezes, nunca abaixo de 0.3 s
      expect(GeradorAleatorio.periodoParaFase(1.2, 1), 1.2);
      expect(GeradorAleatorio.periodoParaFase(1.2, 3), lessThan(1.2));
      expect(GeradorAleatorio.periodoParaFase(0.4, 3), 0.3);
    });

    // Teste 2: Permissões de administrador e indicadores
    test('Só admins entram no painel e não alteram a própria conta', () {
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

      expect(PermissoesAdmin.podeAlterarPerfil(admin, jogador), isTrue);
      expect(PermissoesAdmin.podeAlterarPerfil(admin, admin), isFalse);
      expect(PermissoesAdmin.podeAlterarPerfil(jogador, admin), isFalse);

      // indicador "registos na última semana"
      final hoje = DateTime(2026, 12, 9);
      final contas = [
        criarUtilizador('a', criadoEm: DateTime(2026, 12, 8)),
        criarUtilizador('b', criadoEm: DateTime(2026, 12, 3)),
        criarUtilizador('c', criadoEm: DateTime(2026, 11, 20)),
      ];
      expect(contarRegistosRecentes(contas, hoje), 2);
    });
  });
}
