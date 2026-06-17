import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class MidinComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame>{
  final Vector2 rawMidinPosition;
  bool showLabel = false;
  int quantity = 10;
  bool _isEmptySpriteSet = false;

  MidinComponent(
      this.rawMidinPosition
      ):super(
    size: Vector2(48 * 2.2, 48 * 2.2),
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
    sprite = await Sprite.load('sprites/raw_midin.png');
    position = rawMidinPosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Midin: ${quantity}',
        Vector2(-5, 2), // offset above the sprite
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if(gameRef.showPan3){
      print('midin clicked!');
      if(quantity > 0){
        showLabel = true;
        quantity -= 1;
        Future.delayed(const Duration(seconds: 2), () {
          showLabel = false;
        });
      }

      gameRef.placementState = PlacementState.placingMidin;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPan();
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
    sprite = await Sprite.load('sprites/empty_midin_plate.png');
    size = Vector2(60 * 2.2, 60 * 2.2);
  }
}