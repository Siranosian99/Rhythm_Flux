// // BlocProvider	UserCubit oluşturur ve widget'lara erişilebilir yapar.
// // BlocBuilder	UserState değiştikçe UI'ı günceller.
// // context.read<UserCubit>()	Cubit'in getUser() gibi metodlarını çağırır.
// // BlocListener	Başarı/hata durumunda SnackBar, navigation gibi tek seferlik işlemler yapar.
//

import 'dart:async';
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:rhythm_flux/features/score/score_cubit.dart';
import 'package:rhythm_flux/game/player.dart';
import 'package:rhythm_flux/game/score_board.dart';
import 'package:rhythm_flux/game/score_zone.dart';
import 'package:rhythm_flux/game/timer.dart';
import 'package:rhythm_flux/states/score_state.dart';
import 'package:rhythm_flux/utils/audio_manager.dart';
import 'package:rhythm_flux/widgets/pause_button.dart';

import '../service/bpm_saver/bpm_local_saver.dart';
import '../widgets/door_widget.dart';

class MyGame extends FlameGame
    with HasCollisionDetection, HasGameReference<MyGame>, TapCallbacks {
  bool isGameOver = false;
  bool isPaused = false;

  final ScoreCubit scoreCubit;
  final VoidCallback onExit;

  late GameState state;
  late double beatDuration;
  late TimerGift timerGift;
  late Player player;

  final BpmLocalHelper bpmHelper = BpmLocalHelper();

  final String gameOverTxt = 'GameOver';
  final String playTxt = 'play';

  late PauseButton pauseButton;

  MyGame({required this.onExit, required this.scoreCubit});

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    state = GameState();

    // BPM yükle
    await bpmHelper.init();

    final bpm = bpmHelper.getBpm();
    beatDuration = 60 / bpm;

    // Oyuncu ve oyun bileşenlerini oluştur
    player = Player();
    timerGift = TimerGift();

    pauseButton = createPauseButton();

    // Önce oyun bileşenlerini ekle
    await add(player);
    await add(Square(beatDuration: beatDuration));
    await add(ScoreBoard());
    await add(ScoreZone(player));
    await add(timerGift);
    await add(pauseButton);

    // Oyun bileşenleri yüklendikten sonra müziği başlat.
    // Ses sorunu oyunun yüklenmesini engellemesin.
    unawaited(_startMusicSafely());
  }

  PauseButton createPauseButton() {
    return PauseButton(
      onPause: () async {
        if (isGameOver) return;

        if (isPaused) {
          resumeGame();
          await _startMusicSafely();
        } else {
          pauseGame();
          AudioManager.pause();
        }
      },
    );
  }

  Future<void> _startMusicSafely() async {
    try {
      await AudioManager.playMusic(playTxt);
    } catch (e, stackTrace) {
      print('Music error: $e');
      print(stackTrace);
    }
  }

  void pauseGame() {
    if (isPaused || isGameOver) return;

    isPaused = true;
    pauseEngine();
    overlays.add('PauseMenu');
  }

  void resumeGame() {
    if (isGameOver) return;

    overlays.remove('PauseMenu');
    isPaused = false;
    resumeEngine();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isPaused || isGameOver) return;

    if (player.velocity.length == 0) {
      player.start();
    } else {
      player.stop();
    }
  }

  Future<void> gameOver() async {
    if (isGameOver) return;

    isGameOver = true;
    timerGift.stopSurprise();

    pauseEngine();
    AudioManager.pause();

    overlays.add(gameOverTxt);

    await scoreCubit.saveScore(state.score);
  }

  Future<void> resetGame() async {
    timerGift.stopSurprise();

    isGameOver = false;
    isPaused = false;
    state.score = 0;

    // Eski bileşenleri kaldır
    removeAll(children);

    // Yeni oyun bileşenleri
    player = Player();
    timerGift = TimerGift();
    pauseButton = createPauseButton();

    await add(player);
    player.restart();

    await add(Square(beatDuration: beatDuration));
    await add(ScoreBoard());
    await add(ScoreZone(player));
    await add(timerGift);
    await add(pauseButton);

    overlays.remove(gameOverTxt);
    overlays.remove('PauseMenu');

    resumeEngine();
    AudioManager.resume();
  }

  void exitToMenu() {
    onExit();
  }
}
