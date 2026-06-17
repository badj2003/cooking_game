import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';

import '../cooking_game.dart';

class OilComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame>{
  final Vector2 oilPosition;
  bool showLabel = false;
  int quantity = 10;
  bool _isEmptySpriteSet = false;

  OilComponent(
      this.oilPosition
      ):super(
    size: Vector2(48 * 1.3, 48 * 1.3),
    anchor: Anchor.topLeft,
  );

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.black.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async{
    sprite = await Sprite.load('sprites/oil.png');
    position = oilPosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Oil: ${quantity}',
        Vector2(10, -8), // offset above the sprite
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('oil clicked!');
    if(quantity > 0){
      showLabel = true;
      quantity -= 1;
      Future.delayed(const Duration(seconds: 2), () {
        showLabel = false;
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

    if (quantity == 0 && !_isEmptySpriteSet) {
      _isEmptySpriteSet = true;
      _setEmptySprite();
    }

    // if (quantity==0) {
    //   showLabel = true;
    // }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_oil_bowl.png');
    size = Vector2(48 * 1.6, 48 * 1.6);
  }
}