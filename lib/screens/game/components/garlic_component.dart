import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';

import '../cooking_game.dart';

class GarlicComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  bool _isChopped = false;

  final Vector2 rawGarlicPosition;
  final Vector2 choppingPosition;
  final Vector2 garlicChipPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  GarlicComponent(
      this.rawGarlicPosition,
      this.choppingPosition,
      this.garlicChipPosition,
      ) : super(
    size: Vector2(48 * 1.5, 48 * 1.5),
    anchor: Anchor.topLeft,
  );

  /// 🔥 SINGLE SOURCE OF TRUTH
  int get quantity => gameRef.inventory.getQuantity('garlic');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('garlic/raw_garlic.png');
    position = rawGarlicPosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Garlic: $quantity',
        Vector2(-2, -10),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isChopped) {
      print('garlic chip clicked!');
      return;
    }

    print('garlic clicked!');

    if (gameRef.inventory.consume('garlic')) {
      showLabel = true;

      Future.delayed(const Duration(seconds: 2), () {
        if (isMounted) {
          showLabel = false;
        }
      });
    }

    _playChopAnimation();
  }

  @override
  void update(double dt) {
    super.update(dt);

    final qty = gameRef.inventory.getQuantity('garlic');

    // ❌ empty state
    if (qty == 0 && !_isEmptySpriteSet) {
      _isEmptySpriteSet = true;
      _setEmptySprite();
    }

    // ✅ restore state when buying again
    if (qty > 0 && _isEmptySpriteSet) {
      _isEmptySpriteSet = false;
      _setRawSprite();
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_garlic_plate.png');
    position = Vector2(210, 290);
    size = Vector2(60 * 1.5, 60 * 1.5);
  }

  Future<void> _setRawSprite() async {
    sprite = await Sprite.load('garlic/raw_garlic.png');
    position = rawGarlicPosition;
    size = Vector2(48 * 1.5, 48 * 1.5);
  }

  Future<void> _playChopAnimation() async {
    _isChopped = true;

    final images = await Flame.images.loadAll(
      List.generate(
        12,
            (i) => 'garlic/garlic_chop/frame${i + 1}.png',
      ),
    );

    final animation = SpriteAnimation.spriteList(
      images.map((img) => Sprite(img)).toList(),
      stepTime: 0.16,
      loop: false,
    );

    final animComponent = SpriteAnimationComponent(
      animation: animation,
      size: size,
      position: choppingPosition,
      anchor: Anchor.topLeft,
      priority: 4,
    );

    gameRef.world.add(animComponent);

    await Future.delayed(
      Duration(milliseconds: (12 * 0.06 * 1000).toInt()),
    );

    animComponent.removeFromParent();

    final chopped = GarlicChipComponent(
      onUsed: () {
        _isChopped = false;
        print('_isChopped updated after chip used!');
      },
    )..position = garlicChipPosition;

    gameRef.world.add(chopped);
  }
}

class GarlicChipComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final VoidCallback onUsed;

  GarlicChipComponent({required this.onUsed})
      : super(
    size: Vector2(48 * 1.5, 48),
    anchor: Anchor.topLeft,
    priority: 4,
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('garlic/garlic_chip.png');
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('Use garlic chip for cooking!');
    gameRef.placementState = PlacementState.placingGarlic;
    gameRef.activeIngredient = this;
    gameRef.placeIngredientOnPan();
    onUsed();
    removeFromParent();
    gameRef.closeActiveTooltip();
  }
}