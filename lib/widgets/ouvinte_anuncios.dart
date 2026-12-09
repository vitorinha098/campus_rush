import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modelos/anuncio_modelo.dart';
import '../rotas.dart';
import '../servicos/config_servico.dart';

/// Fica à volta de toda a app (no builder do MaterialApp) e, quando o
/// administrador envia um anúncio novo, mostra-o a todos os jogadores com
/// sessão iniciada. O botão "Ver" abre o ecrã de anúncios.
class OuvinteAnuncios extends StatefulWidget {
  final Widget child;
  const OuvinteAnuncios({super.key, required this.child});

  @override
  State<OuvinteAnuncios> createState() => _OuvinteAnunciosState();
}

class _OuvinteAnunciosState extends State<OuvinteAnuncios> {
  static const String chaveUltimoVisto = 'ultimoAnuncioVisto';

  final ConfigServico servico = ConfigServico();
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  StreamSubscription<User?>? _subAuth;
  StreamSubscription<AnuncioModelo?>? _subAnuncios;

  @override
  void initState() {
    super.initState();
    // Só ouvimos os anúncios quando há sessão iniciada (as regras exigem login).
    _subAuth = FirebaseAuth.instance.authStateChanges().listen((user) {
      _subAnuncios?.cancel();
      _subAnuncios = null;
      if (user != null) {
        _subAnuncios = servico.streamUltimoAnuncio().listen(
          mostrarSeForNovo,
          onError: (_) {}, // sem permissão ou sem rede: ignora
        );
      }
    });
  }

  Future<void> mostrarSeForNovo(AnuncioModelo? anuncio) async {
    if (anuncio == null) return;
    final ultimoVisto = await prefs.getString(chaveUltimoVisto);
    if (ultimoVisto == anuncio.id) return;
    await prefs.setString(chaveUltimoVisto, anuncio.id);
    if (!mounted) return;

    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 8),
        content: Text('📢 ${anuncio.titulo}: ${anuncio.mensagem}'),
        action: SnackBarAction(
          label: 'Ver',
          onPressed: () => appRouter.go('/anuncios'),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _subAuth?.cancel();
    _subAnuncios?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
