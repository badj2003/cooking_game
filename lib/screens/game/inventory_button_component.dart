import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class InventoryButtonComponent extends PositionComponent
    with TapCallbacks, HasGameRef<CookingGame> {

  InventoryButtonComponent({
    required Vector2 position,
  }) : super(
    position: position,
    size: Vector2(50, 50),
    priority: 999,
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    // optional: add sprite later if you want icon image
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final paint = Paint()..color = Colors.blueAccent;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        size.toRect(),
        const Radius.circular(12),
      ),
      paint,
    );

    final textPainter = TextPainter(
      text: const TextSpan(
        text: "SHOP",
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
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
  void onTapDown(TapDownEvent event) {
    gameRef.openInventory();
  }
}