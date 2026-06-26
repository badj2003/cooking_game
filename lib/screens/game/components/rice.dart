import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class RiceComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 ricePosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  RiceComponent(this.ricePosition)
      : super(
    size: Vector2(48 * 3, 36 * 3),
    anchor: Anchor.topLeft,
  );

  /// 🔥 single source of truth
  int get quantity => gameRef.inventory.getQuantity('rice');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    position = ricePosition;
    priority = 4;

    if (quantity > 0) {
      sprite = await Sprite.load('sprites/rice_bucket.png');
    } else {
      sprite = await Sprite.load('sprites/empty_rice_bucket.png');
      _isEmptySpriteSet = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Rice: $quantity',
        Vector2(-2, -10),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!gameRef.showPan2) return;

    print('rice bucket clicked!');

    if (gameRef.inventory.consume('rice')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });

      gameRef.placementState = PlacementState.placeRice;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPlate();
      gameRef.closeActiveTooltip();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    final qty = gameRef.inventory.getQuantity('rice');

    // ❌ empty state
    if (qty == 0 && !_isEmptySpriteSet) {
      _isEmptySpriteSet = true;
      _setEmptySprite();
    }

    // ✅ restore state
    if (qty > 0 && _isEmptySpriteSet) {
      _isEmptySpriteSet = false;
      _setRiceSprite();
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_rice_bucket.png');
  }

  Future<void> _setRiceSprite() async {
    sprite = await Sprite.load('sprites/rice_bucket.png');
  }
}