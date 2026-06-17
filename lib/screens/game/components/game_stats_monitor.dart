import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class GameStatsMonitor extends PositionComponent {
  final GameStats stats;
  late final TextComponent _text;

  GameStatsMonitor({
    required this.stats,
  }) : super(
    position: Vector2(-10, 270),
    priority: 999,
  );

  @override
  Future<void> onLoad() async {
    _text = TextComponent(
      text: stats.displayText,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
      ),
    );

    add(_text);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _text.text = stats.displayText;
  }
}