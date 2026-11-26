import 'package:flame_audio/flame_audio.dart';

/// Efeitos sonoros com flame_audio (Aula 8). Ficheiros em assets/audio/.
/// O [somAtivo] pode ser ligado às Definições do Elemento 1.
class AudioJogo {
  static bool somAtivo = true;

  static Future<void> precarregar() async {
    // pré-carregar para não haver atraso ao tocar
    await FlameAudio.audioCache.loadAll(['colisao.wav', 'credito.wav', 'game_over.wav']);
  }

  static void tocar(String ficheiro) {
    if (somAtivo) {
      FlameAudio.play(ficheiro);
    }
  }
}
