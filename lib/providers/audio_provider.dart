import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../jogo/audio_jogo.dart';

/// Guarda as preferências de som (B6). O jogo lê estes valores
/// para saber se deve tocar música e efeitos.
class AudioProvider extends ChangeNotifier {
  static const _chaveMusica = 'audio_musica';
  static const _chaveEfeitos = 'audio_efeitos';

  bool _musicaAtiva = true;
  bool _efeitosAtivos = true;

  bool get musicaAtiva => _musicaAtiva;
  bool get efeitosAtivos => _efeitosAtivos;

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    _musicaAtiva = prefs.getBool(_chaveMusica) ?? true;
    _efeitosAtivos = prefs.getBool(_chaveEfeitos) ?? true;
    _aplicarAoJogo();
    notifyListeners();
  }

  /// Liga/desliga música e efeitos de uma vez (botão de som do HUD).
  Future<void> definirTudo(bool valor) async {
    await definirMusica(valor);
    await definirEfeitos(valor);
  }

  /// Passa as preferências ao motor de áudio do jogo (Elemento 3).
  void _aplicarAoJogo() =>
      AudioJogo.aplicarPreferencias(musica: _musicaAtiva, efeitos: _efeitosAtivos);

  Future<void> definirMusica(bool valor) async {
    _musicaAtiva = valor;
    _aplicarAoJogo();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveMusica, valor);
  }

  Future<void> definirEfeitos(bool valor) async {
    _efeitosAtivos = valor;
    _aplicarAoJogo();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chaveEfeitos, valor);
  }
}