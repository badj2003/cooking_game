import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/game/cooking_game.dart';
import 'package:collection/collection.dart';
import 'npc_tooltip.dart';

class KuihComponent extends SpriteComponent with TapCallbacks, HasGameRef<CookingGame>{
  final Vector2 kuihPosition;
  bool showLabel = false;
  int quantity = 10;

  KuihComponent(
      this.kuihPosition
      ):super(
    size: Vector2(60 * 1.5, 60 * 1.5),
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
  Future<void> onLoad() async{
    sprite = await Sprite.load('sprites/kuih.png');
    position = kuihPosition;
    priority = 4;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (showLabel) {
      _textPaint.render(
        canvas,
        'kuih: ${quantity}',
        Vector2(24, -12), // offset above the sprite
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final game = gameRef as CookingGame;

    print('kuih — giving item to NPC');

    // find the NPC whose tooltip is currently highlighted
    final highlightedTooltip = game.world.children
        .whereType<NpcTooltipComponent>()
        .firstWhereOrNull((t) => t.highlightCircle);

    if (highlightedTooltip != null && quantity > 0) {
      // give items from this plate to that NPC
      _giveItemsToNpc(highlightedTooltip);
    }

    if(quantity > 0){
      showLabel = true;
      quantity -= 1;
      Future.delayed(const Duration(seconds: 2), () {
        showLabel = false;
      });
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (quantity == 0) {
      _setEmptySprite();
    }

    // if (quantity==0) {
    //   showLabel = true;
    // }
  }

  Future<void> _setEmptySprite() async {
    sprite = await Sprite.load('sprites/empty_huih_plate.png');
    size = Vector2(60 * 1.5, 60 * 1.5);
  }

  void _giveItemsToNpc(NpcTooltipComponent tooltip) {
    final npc = tooltip.ownerNpc;

    // remove those items from the tooltip (so icons disappear)
    tooltip.items.remove(NpcItem.snack);
    tooltip.removeIcon(NpcItem.snack);
    tooltip.highlightCircle = false;

    // if tooltip has no icons left, remove it
    if (tooltip.items.isEmpty) {
      tooltip.removeFromParent();
      npc.tooltip = null;
    }
  }
}