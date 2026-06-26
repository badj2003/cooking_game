import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class BelacanComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 belacanPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  BelacanComponent(this.belacanPosition)
      : super(
    size: Vector2(48 * 1.5, 48 * 1.5),
    anchor: Anchor.topLeft,
  );

  /// Quantity always comes from InventoryManager
  int get quantity => gameRef.inventory.getQuantity('belacan');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    position = belacanPosition;
    priority = 4;

    if (quantity > 0) {
      sprite = await Sprite.load('sprites/belacan.png');
    } else {
      sprite = await Sprite.load('sprites/empty_belacan_bowl.png');
      size = Vector2(60 * 1.5, 60 * 1.5);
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
    // update() will handle sprite switching automatically.
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Belacan: $quantity',
        Vector2(-2, -10),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!gameRef.showPan2) return;

    print('Belacan clicked!');

    if (gameRef.inventory.consume('belacan')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });

      gameRef.placementState = PlacementState.placingBelacan;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPan();
      gameRef.closeActiveTooltip();
    } else {
      print("No belacan left!");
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
        _setBelacanSprite();
      }
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_belacan_bowl.png');
    size = Vector2(60 * 1.5, 60 * 1.5);
  }

  Future<void> _setBelacanSprite() async {
    sprite = await Sprite.load('sprites/belacan.png');
    size = Vector2(48 * 1.5, 48 * 1.5);
  }
}