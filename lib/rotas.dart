import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ecras/admin/ecra_admin_dashboard.dart';
import 'ecras/admin/ecra_admin_jogo.dart';
import 'ecras/auth/ecra_login.dart';
import 'ecras/auth/ecra_recuperar_password.dart';
import 'ecras/auth/ecra_registo.dart';
import 'ecras/ecra_anuncios.dart';
import 'ecras/ecra_campus.dart';
import 'ecras/ecra_jogo_contentor.dart';
import 'ecras/ecra_leaderboard.dart';
import 'ecras/ecra_niveis.dart';
import 'ecras/ecra_perfil.dart';
import 'ecras/ecra_sobre.dart';
import 'ecras/menu/ecra_definicoes.dart';
import 'ecras/menu/ecra_menu.dart';
import 'providers/auth_provider.dart';

/// Router da app. Fica numa variável global para o serviço de notificações
/// poder abrir o ecrã certo quando se toca numa notificação (RC6).
late GoRouter appRouter;

/// Cria o router a partir do estado de autenticação (RC7).
GoRouter criarRouter(AuthProvider auth) {
  const publicas = ['/login', '/registo', '/recuperar-password'];

  appRouter = GoRouter(
    initialLocation: '/menu',
    refreshListenable: auth, // reavalia o redirect quando o login/perfil muda
    redirect: (context, state) {
      // Ainda não sabemos se há sessão: não decidir nada
      if (!auth.inicializado || auth.aCarregarPerfil) return null;

      final local = state.matchedLocation;
      final naPublica = publicas.contains(local);

      if (!auth.estaAutenticado) return naPublica ? null : '/login';
      if (naPublica) return '/menu';
      if (local.startsWith('/admin') && !auth.isAdmin) return '/menu';
      return null;
    },
    routes: [
      // Elemento 1 — autenticação, menu e definições
      GoRoute(path: '/login', builder: (_, __) => const EcraLogin()),
      GoRoute(path: '/registo', builder: (_, __) => const EcraRegisto()),
      GoRoute(path: '/recuperar-password', builder: (_, __) => const EcraRecuperarPassword()),
      GoRoute(path: '/menu', builder: (_, __) => const EcraMenu()),
      GoRoute(path: '/definicoes', builder: (_, __) => const EcraDefinicoes()),

      // Elemento 2 — jogo, perfil e leaderboard
      GoRoute(path: '/niveis', builder: (_, __) => const EcraNiveis()),
      GoRoute(path: '/jogar', redirect: (_, __) => '/niveis'),
      GoRoute(
        path: '/jogar/:nivel',
        builder: (_, state) {
          final nivel = int.tryParse(state.pathParameters['nivel'] ?? '') ?? 1;
          // A key garante um jogo novo ao passar para o nível seguinte
          return EcraJogoContentor(key: ValueKey('nivel_$nivel'), numeroNivel: nivel);
        },
      ),
      GoRoute(path: '/perfil', builder: (_, __) => const EcraPerfil()),
      GoRoute(path: '/leaderboard', builder: (_, __) => const EcraLeaderboard()),
      GoRoute(path: '/campus', builder: (_, __) => const EcraCampus()),

      // Elemento 3 — administração, anúncios e sobre
      GoRoute(path: '/admin/dashboard', builder: (_, __) => const EcraAdminDashboard()),
      GoRoute(path: '/admin/jogo', builder: (_, __) => const EcraAdminJogo()),
      GoRoute(path: '/anuncios', builder: (_, __) => const EcraAnuncios()),
      GoRoute(path: '/sobre', builder: (_, __) => const EcraSobre()),
    ],
  );
  return appRouter;
}
