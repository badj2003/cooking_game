import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'npc_tooltip.dart';
import 'package:untitled/screens/game/cooking_game.dart';

abstract class BaseCharacter extends SpriteAnimationComponent
    with TapCallbacks, HasGameRef<CookingGame> {

  BaseCharacter({Vector2? startSize, int? priority})
      : super(
    size: startSize ?? Vector2(128, 128),
    priority: priority ?? 1,
  );

  late SpriteAnimation walkAnimation;
  late SpriteAnimation frontalAnimation;

  final double speed = 80;

  bool stopped = false;
  double stopX = 450;

  VoidCallback? onTapped;
  VoidCallback? onTooltipEmpty;

  int? slotIndex;

  NpcTooltipComponent? tooltip;

  double npcTimer = 120.0;
  bool timerStarted = false;
  bool npcFailed = false;

  TextComponent? timerText;

  Future<void> loadAnimations();

  @override
  Future<void> onLoad() async {
    await loadAnimations();

    animation = walkAnimation;
    anchor = Anchor.bottomCenter;
    priority = 1;
  }

  @override
  void update(double dt) {
    super.update(dt);

    _handleMovement(dt);
    _handleTimer(dt);
  }

  void _handleMovement(double dt) {
    if (stopped) return;

    final distance = stopX - position.x;

    // still moving
    if (distance.abs() > 1) {
      position.x += speed * dt * distance.sign;
      scale.x = distance < 0 ? -1 : 1;
    } else {
      // ARRIVED (run only once)
      position.x = stopX;
      position.y = 250;

      stopped = true;

      animation = frontalAnimation;
      priority = 2;
      size = Vector2(128, 192);

      _showNpcTooltip();

      timerStarted = true;
      npcFailed = false;
    }
  }

  // TIMER LOGIC
  void _handleTimer(double dt) {
    if (!timerStarted || npcFailed) return;

    npcTimer -= dt;

    if (npcTimer < 0) npcTimer = 0;

    tooltip?.updateTimerLabel(npcTimer);

    //print("npcTimer: $npcTimer");

    if (npcTimer <= 0) {
      npcFailed = true;

      final gameRef = this.gameRef;

      if (tooltip != null && tooltip!.items.isNotEmpty) {
        gameRef.stats.addFailedNpc();
      }

      _removeNpcCompletely();
    }
  }

  @override
  bool onTapDown(TapDownEvent info) {
    info.handled = true;

    final allTooltips =
        parent?.children.whereType<NpcTooltipComponent>().toList() ?? [];

    for (final tt in allTooltips) {
      tt.highlightCircle = false;
    }

    tooltip?.highlightCircle = true;
    onTapped?.call();

    return true;
  }

  // TOOLTIP
  void _showNpcTooltip() {
    if (tooltip != null) return;

    final items = NpcTooltipComponent.randomItems();

    final newTooltip = NpcTooltipComponent(
      ownerNpc: this,
      items: items,
    )..highlightCircle = false;

    tooltip = newTooltip;
    parent?.add(newTooltip);
  }

  void receiveItem(NpcItem item) {
    print('NPC received: $item');
  }

  // REMOVE NPC
  void _removeNpcCompletely() {
    tooltip?.removeFromParent();
    tooltip = null;

    timerText?.removeFromParent();
    timerText = null;

    removeFromParent();

    onTooltipEmpty?.call();
  }
}