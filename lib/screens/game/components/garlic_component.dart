import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';

import '../cooking_game.dart';

class GarlicComponent extends SpriteComponent
    with TapCallbacks, HasGameRef {
  bool _isChopped = false;
  final Vector2 rawGarlicPosition;
  final Vector2 choppingPosition;
  final Vector2 garlicChipPosition;
  bool showLabel = false;
  int quantity = 10;
  bool _isEmptySpriteSet = false;

  GarlicComponent(
      this.rawGarlicPosition,
      this.choppingPosition,
      this.garlicChipPosition)
      : super(
    size: Vector2(48 * 1.5, 48 * 1.5),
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
        'Garlic: ${quantity}',
        Vector2(-2, -10), // offset above the sprite
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isChopped) {
      print('garlic chip clicked!');
    }

    if(_isChopped == false){
      if(quantity > 0){
        showLabel = true;
        quantity -= 1;
        Future.delayed(const Duration(seconds: 2), () {
          showLabel = false;
        });
      }
      _playChopAnimation();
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
    sprite = await Sprite.load('sprites/empty_garlic_plate.png');
    position = Vector2(210, 290);
    size = Vector2(60 * 1.5, 60 * 1.5);
  }

  Future<void> _playChopAnimation() async {
    _isChopped = true;

    final images = await Flame.images.loadAll(
      List.generate(12, (i) => 'garlic/garlic_chop/frame${i + 1}.png'),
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
      priority: 4
    );

    gameRef.world.add(animComponent);

    // wait for animation to finish
    await Future.delayed(
      Duration(milliseconds: (12 * 0.06 * 1000).toInt()),
    );

    animComponent.removeFromParent();

    // 🍽 replace with chopped chili
    final chopped = GarlicChipComponent(
      onUsed: () {
        _isChopped = false; // or true if you want to mark as used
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
    size: Vector2(48*1.5, 48),
    anchor: Anchor.topLeft,
    priority: 4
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
