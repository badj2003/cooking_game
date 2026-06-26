import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class MidinComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 rawMidinPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  MidinComponent(this.rawMidinPosition)
      : super(
    size: Vector2(48 * 2.2, 48 * 2.2),
    anchor: Anchor.topLeft,
  );

  /// Quantity always comes from InventoryManager
  int get quantity => gameRef.inventory.getQuantity('midin');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    position = rawMidinPosition;
    priority = 4;

    if (quantity > 0) {
      sprite = await Sprite.load('sprites/raw_midin.png');
    } else {
      sprite = await Sprite.load('sprites/empty_midin_plate.png');
      size = Vector2(60 * 2.2, 60 * 2.2);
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
    // update() will automatically handle sprite switching.
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Midin: $quantity',
        Vector2(-5, 2),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!gameRef.showPan3) return;

    print('Midin clicked!');

    if (gameRef.inventory.consume('midin')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });

      gameRef.placementState = PlacementState.placingMidin;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPan();
      gameRef.closeActiveTooltip();
    } else {
      print("❌ No midin left!");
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
        _setMidinSprite();
      }
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_midin_plate.png');
    size = Vector2(60 * 2.2, 60 * 2.2);
  }

  Future<void> _setMidinSprite() async {
    sprite = await Sprite.load('sprites/raw_midin.png');
    size = Vector2(48 * 2.2, 48 * 2.2);
  }
}