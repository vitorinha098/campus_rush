import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../rotas.dart';
import '../tema.dart';

/// Chave global para mostrar SnackBars fora de um BuildContext
/// (ex.: quando chega uma push com a app aberta). Ligada no MaterialApp.
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Notificações push (RC6 + B9).
///
/// O ENVIO é feito pelo servidor em `servidor_notificacoes/` (no plano Spark
/// não há Cloud Functions). Aqui a app:
///  1. pede permissão e guarda o token FCM em `users/{uid}.fcmToken`;
///  2. subscreve o tópico `anuncios_globais` (avisos do Administrador);
///  3. ao tocar numa notificação, abre o ecrã indicado no campo `rota`.
class NotificacoesServico {
  static const String topicoGlobal = 'anuncios_globais';

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<User?>? _authSub;

  Future<void> inicializar() async {
    final settings = await _messaging.requestPermission(alert: true, badge: true, sound: true);
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    // subscribeToTopic não existe na Web
    if (!kIsWeb) {
      await _messaging.subscribeToTopic(topicoGlobal);
    }

    // Guarda o token sempre que alguém inicia sessão e quando o token muda
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) _guardarToken(user.uid);
    });
    _messaging.onTokenRefresh.listen((token) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) _gravarToken(uid, token);
    });

    // App aberta: o Android não mostra a push, por isso mostramos um SnackBar
    FirebaseMessaging.onMessage.listen(_mostrarEmPrimeiroPlano);

    // App em segundo plano: o utilizador tocou na notificação
    FirebaseMessaging.onMessageOpenedApp.listen(_abrirRota);

    // App fechada: foi aberta a partir da notificação
    final inicial = await _messaging.getInitialMessage();
    if (inicial != null) {
      // Espera pelo primeiro frame para o router já existir
      WidgetsBinding.instance.addPostFrameCallback((_) => _abrirRota(inicial));
    }
  }

  Future<void> _guardarToken(String uid) async {
    final token = await _messaging.getToken();
    if (token != null) await _gravarToken(uid, token);
  }

  Future<void> _gravarToken(String uid, String token) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({'fcmToken': token}, SetOptions(merge: true));
  }

  void _abrirRota(RemoteMessage mensagem) {
    final rota = mensagem.data['rota'] as String?;
    if (rota != null && rota.startsWith('/')) {
      appRouter.go(rota);
    }
  }

  void _mostrarEmPrimeiroPlano(RemoteMessage mensagem) {
    final titulo = mensagem.notification?.title ?? 'Campus Rush';
    final corpo = mensagem.notification?.body ?? '';
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('$titulo\n$corpo'),
        action: mensagem.data['rota'] != null
            ? SnackBarAction(label: 'Ver', onPressed: () => _abrirRota(mensagem))
            : null,
      ),
    );
  }

  Future<void> dispose() async => _authSub?.cancel();

  /// Feedback visual imediato na app quando o jogador bate o recorde pessoal
  void notificarNovoRecorde(BuildContext context, int novaPontuacao) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: CoresPixel.verde,
        behavior: SnackBarBehavior.floating,
        content: Row(
          children: [
            const Icon(Icons.emoji_events, color: CoresPixel.amarelo),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Novo Recorde Pessoal: $novaPontuacao pontos!',
                style: const TextStyle(fontWeight: FontWeight.bold, color: CoresPixel.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
