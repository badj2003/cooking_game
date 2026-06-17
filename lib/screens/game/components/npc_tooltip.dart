import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/palette.dart';
import 'package:flutter/material.dart';
import '../cooking_game.dart';
import 'base_charater.dart';

class NpcTooltipComponent extends PositionComponent
    with TapCallbacks, HasGameRef<CookingGame> {
  static const double _iconSize = 32.0;
  static const double _padding = 8.0;
  static const double _timerHeight = 18.0;

  final BaseCharacter ownerNpc;
  final Set<NpcItem> items;

  final Set<NpcItem> originalItems;
  late final double orderValue;

  final Paint backgroundPaint = BasicPalette.white.withAlpha(230).paint();
  final Paint highlightPaint = Paint()
    ..color = const Color(0x99FF0000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0;

  bool highlightCircle = false;

  static final _random = Random();

  TextComponent? timerLabel;

  NpcTooltipComponent({
    required this.ownerNpc,
    required this.items,
  }) : originalItems = Set<NpcItem>.from(items) {
    orderValue = originalItems.fold(0, (sum, item) => sum + item.price);
  }

  int get itemCount => originalItems.length;

  @override
  Future<void> onLoad() async {
    priority = 200;

    await _buildIcons();
    _buildTimerLabel();
    _positionTooltip();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _positionTooltip();
    timerLabel?.position = Vector2(size.x / 2, 0);
    updateTimerLabel(ownerNpc.npcTimer);
  }

  Future<void> _buildIcons() async {
    double xOffset = 0;

    for (var item in items) {
      final asset = _assetForItem(item);
      final sprite = await gameRef.images.load(asset);

      add(NpcIconComponent(
        item: item,
        sprite: Sprite(sprite),
        size: Vector2(_iconSize, _iconSize),
        position: Vector2(xOffset, _timerHeight + _padding),
      ));

      xOffset += _iconSize + 8;
    }

    double iconWidth = items.isEmpty ? 0 : xOffset - 8;
    size = Vector2(max(iconWidth, 60), _timerHeight + _padding + _iconSize);
  }

  void _buildTimerLabel() {
    timerLabel?.removeFromParent();

    timerLabel = TextComponent(
      text: '${ownerNpc.npcTimer.ceil()}s',
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, 0),
      priority: 201,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.red,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    add(timerLabel!);
  }

  void updateTimerLabel(double timerValue) {
    timerLabel?.text = '${timerValue.ceil()}s';
  }

  void _positionTooltip() {
    final npcPos = ownerNpc.position;
    final npcHeight = ownerNpc.size.y;

    position = npcPos + Vector2(-60, -npcHeight - size.y + 15);
    anchor = Anchor.topLeft;
  }

  String _assetForItem(NpcItem item) {
    switch (item) {
      case NpcItem.product1:
        return 'sprites/product1.png';
      case NpcItem.drink:
        return 'sprites/teh_c_special.png';
      case NpcItem.snack:
        return 'sprites/kuih.png';
    }
  }

  @override
  void render(Canvas canvas) {
    if (highlightCircle) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.x, size.y),
          const Radius.circular(8),
        ),
        highlightPaint,
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(8),
      ),
      backgroundPaint,
    );

    super.render(canvas);
  }

  /// Remove one icon from the tooltip and reposition the rest
  void removeIcon(NpcItem item) {
    items.remove(item);

    for (final child in children.whereType<NpcIconComponent>().toList()) {
      if (child.item == item) {
        child.removeFromParent();
      }
    }

    _repositionIcons();

    if (items.isEmpty) {
      gameRef.stats.completeOrder(
        orderValue: orderValue,
        itemCount: itemCount,
      );

      removeFromParent();
      ownerNpc.tooltip = null;
      ownerNpc.onTooltipEmpty?.call();
    }
  }

  void _repositionIcons() {
    double xOffset = 0;
    for (final child in children.whereType<NpcIconComponent>()) {
      if (child == timerLabel) continue;
      child.position = Vector2(xOffset, _timerHeight + _padding);
      xOffset += _iconSize + 8;
    }

    double iconWidth = items.isEmpty ? 0 : xOffset - 8;
    size.x = max(iconWidth, 60);
    timerLabel?.position = Vector2(size.x / 2, 0);
  }

  static Set<NpcItem> randomItems() {
    final all = NpcItem.values.toList();
    all.shuffle();
    return all.take(3).toSet();
  }
}

class NpcIconComponent extends SpriteComponent {
  final NpcItem item;

  NpcIconComponent({
    required this.item,
    required Sprite sprite,
    required Vector2 size,
    required Vector2 position,
  }) : super(
    sprite: sprite,
    size: size,
    position: position,
    anchor: Anchor.topLeft,
  );
}