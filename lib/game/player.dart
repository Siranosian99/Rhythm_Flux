import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:rhythm_flux/game/game_screen.dart';

class Player extends SpriteComponent
    with TapCallbacks, HasGameReference<MyGame>, CollisionCallbacks {
  Player()
    : super(
        size: Vector2(200, 200),
        anchor: Anchor.center,
        position: Vector2(210, 900),
      );
  double speed = 500;
  late Vector2 startPosition;
  static bool isFast = false;
  static bool isMoving = false;
  final pos = Vector2.zero();
  late Vector2 velocity;
  final posMain = Vector2(0, 200);
  final double speedMove = 200;

  @override
  FutureOr<void> onLoad() async {
    startPosition = Vector2(210, 840);
    add(
      RectangleHitbox(
        size: size * 0.3,
        position: size * 0.35,
      ),
    );    sprite = await Sprite.load('spaceman.png');
    velocity = pos;
  }

  @override
  void onTapUp(TapUpEvent event) {
    speed += speed;
  }

  void stop() {
    velocity = pos;
  }

  void start() {
    velocity = posMain;
  }

  void restart() {
    position = startPosition.clone();
    velocity = Vector2.zero();
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += isFast ? speed * dt * speedMove : speed * dt;
    if ((position.y - size.y / 2 <= 0)) {
      position.y = size.y / 2;
      speed = speedMove;
    } else if ((position.y + size.y / 2 >= game.size.y)) {
      position.y = game.size.y - size.y / 2;
      speed = -speedMove;
    } else {
      position += velocity * dt;
    }
  }
}
