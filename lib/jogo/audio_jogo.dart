// Áudio com flame_audio (Aula 8) e preferência guardada com
// shared_preferences, como o recorde do exemplo "Chuva de Meteoros".
import 'package:flame_audio/flame_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Música e efeitos sonoros. Ficheiros em assets/audio/ (feitos por nós).
class AudioJogo {
  /// Chave usada no ecrã de Definições (Elemento 1) para ligar/desligar o som.
  static const String chaveSom = 'somAtivo';

  static bool somAtivo = true;

  /// Só fica true depois de carregar(). Assim os testes, que criam o jogo
  /// sem o carregar, nunca tentam tocar som.
  static bool _carregado = false;

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  /// Lê a escolha guardada (ligado por defeito).
  static Future<void> lerPreferencia() async {
    somAtivo = await _prefs.getBool(chaveSom) ?? true;
  }

  static Future<void> carregar() async {
    await lerPreferencia();

    // Pré-carregar para não haver atraso ao tocar.
    await FlameAudio.audioCache.loadAll([
      'colisao.wav',
      'credito.wav',
      'game_over.wav',
      'musica.wav',
    ]);
    FlameAudio.bgm.initialize();
    _carregado = true;
  }

  /// Liga/desliga o som e guarda a escolha no dispositivo.
  /// Usado pelo botão de som do ecrã de jogo (e pode ser usado nas Definições).
  static Future<void> definirSom(bool ativo) async {
    somAtivo = ativo;
    await _prefs.setBool(chaveSom, ativo);
    if (!_carregado) return;
    if (ativo) {
      FlameAudio.bgm.play('musica.wav', volume: 0.3);
    } else {
      FlameAudio.bgm.stop();
    }
  }

  static bool get _podeTocar => _carregado && somAtivo;

  static void tocar(String ficheiro) {
    if (_podeTocar) FlameAudio.play(ficheiro);
  }

  static void iniciarMusica() {
    if (_podeTocar) FlameAudio.bgm.play('musica.wav', volume: 0.3);
  }

  static void pausarMusica() {
    if (_carregado) FlameAudio.bgm.pause();
  }

  static void retomarMusica() {
    if (_podeTocar) FlameAudio.bgm.resume();
  }

  static void pararMusica() {
    if (_carregado) FlameAudio.bgm.stop();
  }
}
