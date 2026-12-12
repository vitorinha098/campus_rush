import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/audio_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'rotas.dart';
import 'servicos/auth_servico.dart';
import 'servicos/notificacoes_servico.dart';
import 'tema.dart';
import 'widgets/ouvinte_anuncios.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await NotificacoesServico().inicializar();
  } catch (e) {
    // Sem rede ou plataforma sem FCM: a app tem de abrir na mesma (RC9)
    debugPrint('Notificações indisponíveis: $e');
  }

  runApp(
    // Gestão de estado (RC8): Provider em toda a app
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()..carregar()),
        ChangeNotifierProvider(create: (_) => AudioProvider()..carregar()),
        Provider(create: (_) => AuthServico()),
        ChangeNotifierProvider(
          create: (c) => AuthProvider(c.read<AuthServico>()),
        ),
      ],
      child: const CampusRushApp(),
    ),
  );
}

class CampusRushApp extends StatefulWidget {
  const CampusRushApp({super.key});

  @override
  State<CampusRushApp> createState() => _CampusRushAppState();
}

class _CampusRushAppState extends State<CampusRushApp> {
  // O router é criado uma só vez; se fosse criado no build,
  // cada mudança de tema reiniciava a navegação.
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = criarRouter(context.read<AuthProvider>());
  }

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();
    return MaterialApp.router(
      title: 'Campus Rush',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      // Elemento 3: mostra os anúncios do administrador em qualquer ecrã
      builder: (context, child) => OuvinteAnuncios(child: child!),
      // Tema pixel art claro/escuro; a escolha é feita nas Definições
      theme: temaPixel(claro: true),
      darkTheme: temaPixel(),
      themeMode: tema.mode,
    );
  }
}
