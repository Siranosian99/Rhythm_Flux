import 'package:flame_audio/flame_audio.dart' show FlameAudio;
import 'package:just_audio/just_audio.dart';

class AudioManager {
  static final AudioPlayer player = AudioPlayer();

  static Future<void> deathMusic() async {
    await FlameAudio.play('death_music.wav', volume: 0.3);
  }

  static Future<void> playMusic(String music) async {
    await player.setAsset('assets/audio/$music.mp3');
    await player.setLoopMode(LoopMode.one);
    await player.play();
  }

  static Future<void> stopMusic() async {
    await player.stop();
  }

  static Future<void> setVolume(double volume) {
    return player.setVolume(volume);
  }

  static Future<void> mute() {
    return player.setVolume(0);
  }

  static Future<void> pause() {
    return player.pause();
  }

  static Future<void> resume() {
    return player.play();
  }

  static Future<void> dispose() {
    return player.dispose();
  }
}
