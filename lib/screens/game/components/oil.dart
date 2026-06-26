import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';

import '../cooking_game.dart';

class OilComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 oilPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  OilComponent(this.oilPosition)
      : super(
    size: Vector2(48 * 1.3, 48 * 1.3),
    anchor: Anchor.topLeft,
  );

  /// 🔥 single source of truth
  int get quantity => gameRef.inventory.getQuantity('oil');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.black.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    position = oilPosition;
    priority = 4;

    if (quantity > 0) {
      sprite = await Sprite.load('sprites/oil.png');
    } else {
      sprite = await Sprite.load('sprites/empty_oil_bowl.png');
      size = Vector2(48 * 1.6, 48 * 1.6);
      _isEmptySpriteSet = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Oil: $quantity',
        Vector2(10, -8),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('oil clicked!');

    if (gameRef.inventory.consume('oil')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });
    }

    gameRef.placementState = PlacementState.placingOil;
    gameRef.activeIngredient = this;
    gameRef.placeIngredientOnPan();
    gameRef.closeActiveTooltip();
  }

  @override
  void update(double dt) {
    super.update(dt);

    final qty = gameRef.inventory.getQuantity('oil');

    if (qty == 0 && !_isEmptySpriteSet) {
      _isEmptySpriteSet = true;
      _setEmptySprite();
    } else if (qty > 0 && _isEmptySpriteSet) {
      _isEmptySpriteSet = false;
      _setOilSprite();
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_oil_bowl.png');
    size = Vector2(48 * 1.6, 48 * 1.6);
  }

  Future<void> _setOilSprite() async {
    sprite = await Sprite.load('sprites/oil.png');
    size = Vector2(48 * 1.3, 48 * 1.3);
  }
}