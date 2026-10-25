import 'dart:async';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:rhythm_flux/game/player.dart';
import 'package:rhythm_flux/learn.dart' hide MyGame;
import '../game/game_screen.dart';
import '../utils/audio_manager.dart';

class Square extends RectangleComponent
    {
  final double beatDuration;
  Square({
    required this.beatDuration,
  });


  @override
  FutureOr<void> onLoad() async {
  await  super.onLoad();
    add(
      Paddle(
        speed: 100 / beatDuration,
        isLeft: true,
        color: Colors.purpleAccent,
        moveX: true,
        maxDistance: 100,
        startX: 120,
      ),
    );
    add(
      Paddle(
        speed: 100 / beatDuration,
        isLeft: false,
        color: Colors.blueAccent,
        moveX: true,
        maxDistance: 100,
        startX: 350,
      ),
    );
  }
}

class Paddle extends RectangleComponent
    with HasGameReference<MyGame>, CollisionCallbacks {
  double speed;
  final bool isLeft;
  final Color color;
  final bool moveX;
  final double maxDistance;
  final double startX;
  static bool isTransparent = false;

  Paddle({
    required this.color,
    required this.speed,
    required this.isLeft,
    required this.moveX,
    required this.maxDistance,
    required this.startX,
  }) : super(
         size: Vector2(30, 200),
         anchor: Anchor.center,
       );

  @override
  void render(Canvas canvas) {
    paint.color = isTransparent ? Colors.transparent : color;
    super.render(canvas);
  }

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());

    double centerY = game.size.y / 2;
    if (isLeft) {
      position = Vector2(80, centerY);
    } else {
      position = Vector2(game.size.x - 80, centerY);
    }
  }

 @override
  void update(double dt) {
    super.update(dt);

    if (!moveX) return;

    position.x += speed * dt;

    final distance = position.x - startX;

    if (distance >= maxDistance) {
      position.x = startX + maxDistance;
      speed = -speed;
    } else if (distance <= -maxDistance) {
      position.x = startX - maxDistance;
      speed = -speed;
    }
  }
  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    if (other is Player) {

      game.gameOver();
      game.add(
        ParticleSystemComponent(
          position: intersectionPoints.first,
          particle: Particle.generate(
            count: 20,
            lifespan: 0.5,
            generator: (i) => AcceleratedParticle(
              acceleration: Vector2(1, 100),
              speed: Vector2.random() * 100,
              child: CircleParticle(
                radius: 1,
                paint: Paint()..color = Colors.red,
              ),
            ),
          ),
        ),
      );
      AudioManager.deathMusic();
    }
    super.onCollisionStart(intersectionPoints, other);
  }
}
