import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:untitled/screens/game/components/pan_tooltip.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class IngredientTapArea extends PositionComponent with TapCallbacks {
  final IngredientType ingredient;
  final PanTooltipComponent tooltip;
  final bool isMarked;

  IngredientTapArea({
    required this.ingredient,
    required this.tooltip,
    required this.isMarked,
  });

  @override
  void onTapDown(TapDownEvent event) {
    print("IngredientTapArea");
    if (isMarked) {
      print('Ingredient already added');
      return;
    }

    tooltip.markIngredient(ingredient);
  }
}
