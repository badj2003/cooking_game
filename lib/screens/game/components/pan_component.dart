import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:untitled/screens/game/cooking_game.dart';

class PanComponent extends SpriteComponent
    with TapCallbacks, HasGameRef<CookingGame> {

  final int index;
  final Vector2 initialPosition;

  bool hasChiliChip = false;
  bool hasOil = false;
  bool hasGarlicChip = false;
  bool hasBelacan = false;
  bool hasMidin = false;
  bool hasSugar = false;
  bool hasSalt = false;
  bool stageDelayRunning = false;

  TimerComponent? stageTimer;

  PanComponent({
    required this.index,
    required this.initialPosition,
  }) : super(
    size: Vector2(100 * 1, 100 * 1),
    anchor: Anchor.topLeft,
  );

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('cooking/pan1.png');
    position = initialPosition;
    priority = 4;
  }

  bool get isComplete1 => hasChiliChip && hasOil && hasGarlicChip;
  bool get isComplete2 => isComplete1 && hasBelacan;
  bool get isComplete3 => isComplete2 && hasMidin;
  bool get isComplete4 => isComplete3 && hasSugar && hasSalt;

  @override
  void onTapDown(TapDownEvent event) {
    final game = gameRef as CookingGame;

    if (isComplete1 && isComplete2 && isComplete3 && isComplete4) {
      //print('Pan $index is complete — nothing to do!');
      gameRef.placementState = PlacementState.placeCookedMidin;
      gameRef.activeIngredient = this;
      gameRef.placeIngredientOnPlate();
      gameRef.closeActiveTooltip();
      hasChiliChip = false;
      hasOil = false;
      hasGarlicChip = false;
      hasBelacan = false;
      hasMidin = false;
      hasSugar = false;
      hasSalt = false;
      refreshPanSprite();
      return;
    }

    game.showPanTooltip(this);
  }

  Future<void> refreshPanSprite() async {
    // prevent multiple triggers
    if (stageDelayRunning) return;
    stageDelayRunning = true;

    stageTimer = TimerComponent(
      period: 0.8, // 800ms delay
      repeat: false,
      onTick: () async {
        int num = 1;

        if (isComplete4) {
          gameRef.showPan5 = true;
          num = 5;
        } else if (isComplete3) {
          gameRef.showPan4 = true;
          num = 4;
        } else if (isComplete2) {
          gameRef.showPan3 = true;
          num = 3;
        } else if (isComplete1) {
          gameRef.showPan2 = true;
          num = 2;
        }

        sprite = await Sprite.load('cooking/pan$num.png');
        position = initialPosition;
        priority = 4;
        size = Vector2(95, 95);

        stageDelayRunning = false;
      },
    );

    add(stageTimer!);
  }
}