import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class SugarComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 sugarPosition;
  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  SugarComponent(this.sugarPosition)
      : super(
    size: Vector2(48 * 1.2, 48 * 1.2),
    anchor: Anchor.topLeft,
  );

  /// Quantity comes directly from InventoryManager
  int get quantity => gameRef.inventory.getQuantity('sugar');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.black.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    position = sugarPosition;
    priority = 4;

    if (quantity > 0) {
      sprite = await Sprite.load('sprites/sugar.png');
    } else {
      sprite = await Sprite.load('sprites/empty_seasoning_bowl.png');
      _isEmptySpriteSet = true;
    }

    gameRef.inventory.addListener(_inventoryChanged);
  }

  @override
  void onRemove() {
    gameRef.inventory.removeListener(_inventoryChanged);
    super.onRemove();
  }

  void _inventoryChanged() {
    // Inventory changed.
    // update() will automatically switch the sprite if needed.
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        '$quantity',
        Vector2(20, -14),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!gameRef.showPan4) return;

    if (!gameRef.isPanTooltipActive) {
      print("No pan tooltip active!");
      return;
    }

    print("Sugar clicked!");

    if (gameRef.inventory.consume('sugar')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });

      gameRef.placementState = PlacementState.placingSugar;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPan();
      gameRef.closeActiveTooltip();
    } else {
      print("No sugar left!");
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (quantity == 0) {
      if (!_isEmptySpriteSet) {
        _isEmptySpriteSet = true;
        _setEmptySprite();
      }
    } else {
      if (_isEmptySpriteSet) {
        _isEmptySpriteSet = false;
        _setSugarSprite();
      }
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_seasoning_bowl.png');
  }

  Future<void> _setSugarSprite() async {
    sprite = await Sprite.load('sprites/sugar.png');
  }
}