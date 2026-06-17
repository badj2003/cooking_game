import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:untitled/screens/game/components/plate_component.dart';
import '../cooking_game.dart';
import 'ingredient_tap_area1.dart';

class PlateTooltipComponent extends PositionComponent with TapCallbacks, HasGameRef {
  final PlateComponent plate;
  final Paint backgroundPaint = BasicPalette.white.withAlpha(200).paint();

  PlateTooltipComponent({required this.plate});

  final double iconSize = 60;

  @override
  Future<void> onLoad() async {
    priority = 100;

    position = plate.position + Vector2(0, -60);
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
      IngredientType.rice,
      'sprites/rice.png',
      plate.hasRice,
    );

    tryAddIcon(
      IngredientType.cooked_midin,
      'cooking/pan5.png',
      plate.hasCookedMidin,
    );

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
        IngredientTapArea1(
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
      case IngredientType.rice:
        plate.hasRice = true;
        break;
      case IngredientType.cooked_midin:
        plate.hasCookedMidin = true;
        break;
      default:
        break;
    }

    plate.refreshPlateSprite();
    removeFromParent(); // close tooltip
  }
}
