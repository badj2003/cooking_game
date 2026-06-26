import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';
import 'package:collection/collection.dart';
import 'npc_tooltip.dart';

class TehCSpecialComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 tehCSpecialPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  TehCSpecialComponent(this.tehCSpecialPosition)
      : super(
    size: Vector2(24 * 1.5, 48 * 1.5),
    anchor: Anchor.topLeft,
  );

  /// 🔥 single source of truth
  int get quantity => gameRef.inventory.getQuantity('teh_c_special');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('sprites/teh_c_special.png');
    position = tehCSpecialPosition;
    priority = 20;

    if (quantity == 0) {
      sprite = await Sprite.load('sprites/empty_cup.png');
      _isEmptySpriteSet = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'Teh C Special: $quantity',
        Vector2(-28, -10),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final game = gameRef as CookingGame;

    print('teh c special — giving item to NPC');

    final highlightedTooltip = game.world.children
        .whereType<NpcTooltipComponent>()
        .firstWhereOrNull((t) => t.highlightCircle);

    if (quantity > 0) {
      if (highlightedTooltip != null) {
        _giveItemsToNpc(highlightedTooltip);
      }

      if (gameRef.inventory.consume('teh_c_special')) {
        showLabel = true;

        Future.delayed(const Duration(seconds: 2), () {
          if (isMounted) {
            showLabel = false;
          }
        });
      }
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    final qty = gameRef.inventory.getQuantity('teh_c_special');

    // ❌ empty state
    if (qty == 0 && !_isEmptySpriteSet) {
      _isEmptySpriteSet = true;
      _setEmptySprite();
    }

    // (optional) restore if restocked
    if (qty > 0 && _isEmptySpriteSet) {
      _isEmptySpriteSet = false;
      _setTehCSpecialSprite();
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_cup.png');
    size = Vector2(24 * 1.5, 48 * 1.5);
  }

  Future<void> _setTehCSpecialSprite() async {
    sprite = await Sprite.load('sprites/teh_c_special.png');
    size = Vector2(24 * 1.5, 48 * 1.5);
  }

  void _giveItemsToNpc(NpcTooltipComponent tooltip) {
    final npc = tooltip.ownerNpc;

    tooltip.items.remove(NpcItem.drink);
    tooltip.removeIcon(NpcItem.drink);
    tooltip.highlightCircle = false;

    if (tooltip.items.isEmpty) {
      tooltip.removeFromParent();
      npc.tooltip = null;
    }
  }
}