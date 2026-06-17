import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class RiceComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame>{
  final Vector2 ricePosition;
  bool showLabel = false;
  int quantity = 10;
  bool _isEmptySpriteSet = false;

  RiceComponent(
      this.ricePosition
      ):super(
    size: Vector2(48 * 3, 36 * 3),
    anchor: Anchor.topLeft,
  );

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async{
    sprite = await Sprite.load('sprites/rice_bucket.png');
    position = ricePosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Rice: ${quantity}',
        Vector2(-2, -10), // offset above the sprite
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if(gameRef.showPan2){
      print('rice bucket clicked!');
      if(quantity > 0){
        showLabel = true;
        quantity -= 1;
        Future.delayed(const Duration(seconds: 2), () {
          showLabel = false;
        });
      }

      gameRef.placementState = PlacementState.placeRice;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPlate();
      gameRef.closeActiveTooltip();
    }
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
    sprite = await Sprite.load('sprites/empty_rice_bucket.png');
  }
}