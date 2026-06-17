import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

import 'pan_component.dart';

class SaltComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame>{
  final Vector2 saltPosition;
  bool showLabel = true;
  int quantity = 10;
  bool _isEmptySpriteSet = false;
  PanComponent? pan;

  SaltComponent(
      this.saltPosition
      ):super(
    size: Vector2(48 * 1.2, 48 * 1.2),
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
    sprite = await Sprite.load('sprites/salt.png');
    position = saltPosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        '${quantity}',
        Vector2(22, -14), // offset above the sprite
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if(gameRef.showPan4){
      if (!gameRef.isPanTooltipActive) {
        print("⚠️ No pan tooltip active!");
        return;
      }

      print('salt clicked!');

      if(quantity > 0){
        quantity -= 1;
      }

      if (gameRef.inventory.consume('salt')) {
        gameRef.placementState = PlacementState.placingSalt;
        gameRef.activeIngredient = this;
        gameRef.placeIngredientOnPan();
        gameRef.closeActiveTooltip();
      }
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
    sprite = await Sprite.load('sprites/empty_seasoning_bowl.png');
  }
}