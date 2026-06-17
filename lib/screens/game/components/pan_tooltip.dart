import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:untitled/screens/game/components/ingredient_tap_area.dart';
import '../cooking_game.dart';
import 'pan_component.dart';

class PanTooltipComponent extends PositionComponent with TapCallbacks, HasGameRef {
  final PanComponent pan;
  final Paint backgroundPaint = BasicPalette.white.withAlpha(200).paint();

  PanTooltipComponent({required this.pan});

  final double iconSize = 48;

  @override
  Future<void> onLoad() async {
    priority = 100;

    position = pan.position + Vector2(0, -60);
    size = Vector2(180, 60);

    double xOffset = 0;

    void tryAddIcon(IngredientType type, String asset, bool marked) {
      if (!marked) {
        add(
          _ingredientIcon(
            type,
            asset,
            xOffset ~/ (iconSize + 20),
            marked,
          ),
        );
        xOffset += iconSize + 20;
      }
    }

    tryAddIcon(
      IngredientType.chiliChip,
      'chili/chili_chip.png',
      pan.hasChiliChip,
    );

    tryAddIcon(
      IngredientType.oil,
      'sprites/oil.png',
      pan.hasOil,
    );

    tryAddIcon(
      IngredientType.garlicChip,
      'garlic/garlic_chip.png',
      pan.hasGarlicChip,
    );

    if(pan.isComplete1){
      tryAddIcon(
        IngredientType.belacan,
        'sprites/belacan.png',
        pan.hasBelacan,
      );
    }

    if(pan.isComplete2){
      tryAddIcon(
        IngredientType.midin,
        'sprites/raw_midin.png',
        pan.hasMidin,
      );
    }

    if(pan.isComplete3){
      print("pan.iscomplete3: ${pan.isComplete3}");
      tryAddIcon(
        IngredientType.sugar,
        'sprites/sugar.png',
        pan.hasSugar,
      );

      tryAddIcon(
        IngredientType.salt,
        'sprites/salt.png',
        pan.hasSalt,
      );
    }


    // Adjust width to fit icons shown
    size = Vector2(xOffset == 0 ? size.x : xOffset - 20, size.y);
  }


  @override
  void render(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(10),
      ),
      backgroundPaint,
    );

    super.render(canvas);
  }

  SpriteComponent _ingredientIcon(
      IngredientType type,
      String asset,
      int index,
      bool marked,
      ) {
    return SpriteComponent(
      sprite: Sprite(game.images.fromCache(asset)),
      size: Vector2(iconSize, iconSize),
      position: Vector2(index * (iconSize + 20), 0),
      anchor: Anchor.topLeft,
    )
      ..add(
        IngredientTapArea(
          ingredient: type,
          tooltip: this,
          isMarked: marked,
        ),
      );
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!event.handled) {
      removeFromParent();
    }
  }

  void markIngredient(IngredientType type) {
    print("markIngredient");
    switch (type) {
      case IngredientType.chiliChip:
        pan.hasChiliChip = true;
        break;
      case IngredientType.oil:
        pan.hasOil = true;
        break;
      case IngredientType.garlicChip:
        pan.hasGarlicChip = true;
        break;
      case IngredientType.belacan:
        pan.hasBelacan = true;
        break;
      case IngredientType.midin:
        pan.hasMidin = true;
        break;
      case IngredientType.sugar:
        pan.hasSugar = true;
        break;
      case IngredientType.salt:
        pan.hasSalt = true;
        break;
      default:
        break;
    }

    pan.refreshPanSprite();
    removeFromParent(); // close tooltip
  }
}
