//
// import 'package:flame/collisions.dart';
// import 'package:flame/components.dart';
// import 'package:rhythm_flux/game/game_screen.dart';
// import 'package:rhythm_flux/game/player.dart';
//
// class ScoreZone extends PositionComponent
//     with CollisionCallbacks, HasGameReference<MyGame> {
//
//   final Player player;
//
//   bool counted = false;
//
//   final double top = 600;
//   final double bottom = 398;
//
//   ScoreZone(this.player)
//       : super(
//     size: Vector2(230, 230),
//     position: Vector2(120, 390),
//   );
//
//   @override
//   Future<void> onLoad() async {
//     await super.onLoad();
//
//     add(
//       RectangleHitbox(
//         collisionType: CollisionType.passive,
//       ),
//     );
//   }
//
//   @override
//   void onCollisionStart(PositionComponent other) {
//     super.onCollisionStart(other);
//
//     if (other is Player) {
//       counted = false;
//     }
//   }
//
//   @override
//   void onCollisionEnd(PositionComponent other) {
//     super.onCollisionEnd(other);
//
//     if (other is! Player || counted) return;
//
//     final playerTop = other.y - other.height / 2;
//     final playerBottom = other.y + other.height / 2;
//
//     final passedZone =
//         playerBottom <= top || playerTop >= bottom;
//
//     if (passedZone) {
//       counted = true;
//       game.state.addScore();
//
//       print('SCORE: ${game.state.score}');
//     }
//   }
// }
