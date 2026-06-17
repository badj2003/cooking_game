import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class MenuButtonComponent extends PositionComponent with TapCallbacks {
  MenuButtonComponent({required Vector2 position}) {
    this.position = position;
    size = Vector2(50, 50);
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = Colors.black.withOpacity(0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(size.toRect(), Radius.circular(10)),
      paint,
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: "≡",
        style: TextStyle(color: Colors.white, fontSize: 40),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        (size.y - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool onTapUp(TapUpEvent event) {
    final game = findGame() as FlameGame;

    game.pauseEngine();
    game.overlays.add('PauseMenu');
    return true;
  }
}