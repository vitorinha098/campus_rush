import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'rotas.dart';
import 'servicos/notificacoes_servico.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  try {
    await NotificacoesServico().inicializar();
  } catch (e) {
    // Sem rede ou plataforma sem FCM: a app tem de abrir na mesma (RC9)
    debugPrint('Notificações indisponíveis: $e');
  }

  runApp(const CampusRushApp());
}

class CampusRushApp extends StatelessWidget {
  const CampusRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Campus Rush',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: ThemeData.dark(useMaterial3: true),
    );
  }
}