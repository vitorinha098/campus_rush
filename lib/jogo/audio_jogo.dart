// Áudio com flame_audio (Aula 8), adaptado do exemplo "Chuva de Meteoros".
import 'package:flame_audio/flame_audio.dart';

/// Música e efeitos sonoros do jogo (Elemento 3). Ficheiros em assets/audio/.
///
/// As preferências (música e efeitos ligados/desligados) são do AudioProvider
/// (Elemento 1), que as guarda no dispositivo e as passa para aqui com
/// [aplicarPreferencias] — B6: "opção para desligar guardada nas definições".
class AudioJogo {
  static bool musicaAtiva = true;
  static bool efeitosAtivos = true;

  /// Há algum som ligado? (ícone do botão de som no HUD)
  static bool get somAtivo => musicaAtiva || efeitosAtivos;

  /// Só fica true depois de carregar(). Assim os testes, que criam o jogo
  /// sem o carregar, nunca tentam tocar som.
  static bool _carregado = false;

  static Future<void> carregar() async {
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

  /// Chamado pelo AudioProvider sempre que as preferências mudam.
  static void aplicarPreferencias({required bool musica, required bool efeitos}) {
    final musicaMudou = musica != musicaAtiva;
    musicaAtiva = musica;
    efeitosAtivos = efeitos;
    if (!_carregado || !musicaMudou) return;
    if (musica && FlameAudio.bgm.isPlaying == false) {
      FlameAudio.bgm.play('musica.wav', volume: 0.3);
    } else if (!musica) {
      FlameAudio.bgm.stop();
    }
  }

  static void tocar(String ficheiro) {
    if (_carregado && efeitosAtivos) FlameAudio.play(ficheiro);
  }

  static void iniciarMusica() {
    if (_carregado && musicaAtiva) FlameAudio.bgm.play('musica.wav', volume: 0.3);
  }

  static void pausarMusica() {
    if (_carregado) FlameAudio.bgm.pause();
  }

  static void retomarMusica() {
    if (_carregado && musicaAtiva) FlameAudio.bgm.resume();
  }

  static void pararMusica() {
    if (_carregado) FlameAudio.bgm.stop();
  }
}
