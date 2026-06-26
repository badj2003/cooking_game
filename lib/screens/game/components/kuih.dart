import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';
import 'package:collection/collection.dart';
import 'npc_tooltip.dart';

class KuihComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  final Vector2 kuihPosition;

  bool showLabel = false;
  bool _isEmptySpriteSet = false;

  KuihComponent(this.kuihPosition)
      : super(
    size: Vector2(60 * 1.5, 60 * 1.5),
    anchor: Anchor.topLeft,
  );

  /// 🔥 inventory source of truth
  int get quantity => gameRef.inventory.getQuantity('kuih');

  final TextPaint _textPaint = TextPaint(
    style: TextStyle(
      color: BasicPalette.white.color,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    ),
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('sprites/kuih.png');
    position = kuihPosition;
    priority = 4;

    if (quantity == 0) {
      sprite = await Sprite.load('sprites/empty_huih_plate.png');
      _isEmptySpriteSet = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'kuih: $quantity',
        Vector2(24, -12),
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final game = gameRef as CookingGame;

    print('kuih — giving item to NPC');

    final highlightedTooltip = game.world.children
        .whereType<NpcTooltipComponent>()
        .firstWhereOrNull((t) => t.highlightCircle);

    /// 🔥 ONLY proceed if we still have items
    if (quantity > 0) {
      if (highlightedTooltip != null) {
        _giveItemsToNpc(highlightedTooltip);
      }

      /// 🔥 consume from inventory (NOT local variable)
      if (gameRef.inventory.consume('kuih')) {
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

    final qty = gameRef.inventory.getQuantity('kuih');

    // ❌ empty state
    if (qty == 0 && !_isEmptySpriteSet) {
      _isEmptySpriteSet = true;
      _setEmptySprite();
    }

    // (optional safety restore if restocked)
    if (qty > 0 && _isEmptySpriteSet) {
      _isEmptySpriteSet = false;
      _setKuihSprite();
    }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_huih_plate.png');
    size = Vector2(60 * 1.5, 60 * 1.5);
  }

  Future<void> _setKuihSprite() async {
    sprite = await Sprite.load('sprites/kuih.png');
    size = Vector2(60 * 1.5, 60 * 1.5);
  }

  void _giveItemsToNpc(NpcTooltipComponent tooltip) {
    final npc = tooltip.ownerNpc;

    tooltip.items.remove(NpcItem.snack);
    tooltip.removeIcon(NpcItem.snack);
    tooltip.highlightCircle = false;

    if (tooltip.items.isEmpty) {
      tooltip.removeFromParent();
      npc.tooltip = null;
    }
  }
}