import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class SaltComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 saltPosition;
  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  SaltComponent(this.saltPosition)
      : super(
    size: Vector2(48 * 1.2, 48 * 1.2),
    anchor: Anchor.topLeft,
  );

  /// Quantity always comes from InventoryManager
  int get quantity => gameRef.inventory.getQuantity('salt');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.black.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    position = saltPosition;
    priority = 4;

    if (quantity > 0) {
      sprite = await Sprite.load('sprites/salt.png');
    } else {
      sprite = await Sprite.load('sprites/empty_seasoning_bowl.png');
      _isEmptySpriteSet = true;
    }

    // Listen for inventory updates
    gameRef.inventory.addListener(_inventoryChanged);
  }

  @override
  void onRemove() {
    gameRef.inventory.removeListener(_inventoryChanged);
    super.onRemove();
  }

  void _inventoryChanged() {
    // Flame redraws every frame, so nothing is required here.
    // The update() method will handle sprite changes automatically.
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        '$quantity',
        Vector2(22, -14),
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

    print("Salt clicked!");

    // Consume one salt from inventory
    if (gameRef.inventory.consume('salt')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });

      gameRef.placementState = PlacementState.placingSalt;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPan();
      gameRef.closeActiveTooltip();
    } else {
      print("No salt left!");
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
        _setSaltSprite();
      }
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_seasoning_bowl.png');
  }

  Future<void> _setSaltSprite() async {
    sprite = await Sprite.load('sprites/salt.png');
  }
}