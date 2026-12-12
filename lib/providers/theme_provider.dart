import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _chave = 'theme_mode';

  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  // Lê a preferência guardada (chamado no arranque da app)
  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString(_chave);
    _mode = ThemeMode.values.firstWhere(
      (m) => m.name == guardado,
      orElse: () => ThemeMode.system,
    );
    notifyListeners();
  }

  Future<void> definir(ThemeMode novo) async {
    _mode = novo;
    notifyListeners(); // atualiza a interface logo
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave, novo.name);
  }
}