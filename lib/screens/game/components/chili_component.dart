import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/components/pan_component.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class ChiliComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  bool _isChopped = false;

  final Vector2 rawChiliPosition;
  final Vector2 choppingPosition;
  final Vector2 chiliChipPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  ChiliComponent(
      this.rawChiliPosition,
      this.choppingPosition,
      this.chiliChipPosition,
      ) : super(
    size: Vector2(48 * 1.5, 48 * 1.5),
    anchor: Anchor.topLeft,
  );

  /// 🔥 SINGLE SOURCE OF TRUTH
  int get quantity => gameRef.inventory.getQuantity('chili');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('chili/raw_chili.png');
    position = rawChiliPosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Chili: $quantity',
        Vector2(-2, -10),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_isChopped) {
      print('Chili chip clicked!');
    }

    if (_isChopped == false) {
      print('chili clicked!');

      if (gameRef.inventory.consume('chili')) {
        showLabel = true;

        Future.delayed(const Duration(seconds: 2), () {
          if (isMounted) {
            showLabel = false;
          }
        });
      }

      _playChopAnimation();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    final qty = gameRef.inventory.getQuantity('chili');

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
    sprite = await Sprite.load('sprites/empty_chili_plate.png');
    position = Vector2(125, 270);
    size = Vector2(72 * 1.5, 72 * 1.5);
  }

  Future<void> _setRawSprite() async {
    sprite = await Sprite.load('chili/raw_chili.png');
    position = rawChiliPosition;
    size = Vector2(48 * 1.5, 48 * 1.5);
  }

  Future<void> _playChopAnimation() async {
    _isChopped = true;

    final images = await Flame.images.loadAll(
      List.generate(
        12,
            (i) => 'chili/chili_chop/frame${i + 1}.png',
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

    final chopped = ChiliChipComponent(
      onUsed: () {
        _isChopped = false;
        print('_isChopped updated after chip used!');
      },
    )..position = chiliChipPosition;

    gameRef.world.add(chopped);
  }
}

class ChiliChipComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final VoidCallback onUsed;

  ChiliChipComponent({required this.onUsed})
      : super(
    size: Vector2(48 * 1.5, 48),
    anchor: Anchor.topLeft,
    priority: 4,
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('chili/chili_chip.png');
  }

  @override
  void onTapDown(TapDownEvent event) {
    print('Use chili chip for cooking!');
    gameRef.placementState = PlacementState.placingChili;
    gameRef.activeIngredient = this;
    gameRef.placeIngredientOnPan();
    removeFromParent();
    onUsed();
    gameRef.closeActiveTooltip();
  }
}