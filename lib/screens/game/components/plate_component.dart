import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:untitled/screens/game/cooking_game.dart';
import 'package:collection/collection.dart';
import 'npc_tooltip.dart';

class PlateComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {

  final int index;
  final Vector2 initialPosition;

  bool hasRice = false;
  bool hasCookedMidin = false;

  PlateComponent({
    required this.index,
    required this.initialPosition,
  }) : super(
    size: Vector2(70, 70),
    anchor: Anchor.topLeft,
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('sprites/plate.png');
    position = initialPosition;
    priority = 4;
  }

  bool get isComplete1 => hasRice && hasCookedMidin;

  @override
  void onTapDown(TapDownEvent event) {
    final game = gameRef as CookingGame;

    if (isComplete1) {
      print('Plate $index is complete — giving item to NPC');

      // find the NPC whose tooltip is currently highlighted
      final highlightedTooltip = game.world.children
          .whereType<NpcTooltipComponent>()
          .firstWhereOrNull((t) => t.highlightCircle);

      if (highlightedTooltip != null) {
        // give items from this plate to that NPC
        _giveItemsToNpc(highlightedTooltip);
      }

      return;
    }

    game.showPlateTooltip(this);
  }

  Future<void> refreshPlateSprite() async {
    print("complete1: $isComplete1");
    // print('Pan: ${index}');
    // print('  ChiliChip: ${hasChiliChip}');
    // print('  Oil:       ${hasOil}');
    // print('  Garlic:    ${hasGarlicChip}');
    // print('  Belacan:       ${hasBelacan}');
    // print('  Midin:    ${hasMidin}');
    int num = 1;
    if(isComplete1){
      sprite = await Sprite.load('sprites/product1.png');
      position = initialPosition;
      priority = 4;
      size = Vector2(100,70);
    }else{
      sprite = await Sprite.load('sprites/plate.png');
      position = initialPosition;
      priority = 4;
      size = Vector2(70, 70);
    }
  }

  void _giveItemsToNpc(NpcTooltipComponent tooltip) {
    final npc = tooltip.ownerNpc;

    // transfer rice
    if (hasRice) {
      hasRice = false;
    }

    // transfer cooked midin
    if (hasCookedMidin) {
      hasCookedMidin = false;
    }

    // update this plate sprite
    refreshPlateSprite();

    // remove those items from the tooltip (so icons disappear)
    tooltip.items.remove(NpcItem.product1);
    tooltip.removeIcon(NpcItem.product1);
    tooltip.highlightCircle = false;

    // if tooltip has no icons left, remove it
    if (tooltip.items.isEmpty) {
      tooltip.removeFromParent();
      npc.tooltip = null;
    }
  }

}
