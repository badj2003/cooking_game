import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:untitled/screens/game/components/malay_character.dart';
import 'package:untitled/screens/game/components/chinese_character.dart';
import 'package:untitled/screens/game/components/iban_character.dart';
import 'package:untitled/screens/game/components/old_man_character.dart';

import 'base_charater.dart';

class NpcManager extends Component {
  final FlameGame game;
  final Random random = Random();

  NpcManager(this.game);

  final List<Vector2> slotPositions = [
    Vector2(200, 500),
    Vector2(500, 500),
    Vector2(650, 500),
    Vector2(350, 800),
  ];

  final List<bool> slotOccupied = [false, false, false, false];

  /// Keeps track which slot has which character
  final Map<int, BaseCharacter> activeChars = {};

  void spawnToEmptySlot({int delayMs = 2000}) async{
    final emptySlots = <int>[];

    // Find all empty slots
    for (int i = 0; i < slotOccupied.length; i++) {
      if (!slotOccupied[i]) {
        emptySlots.add(i);
      }
    }

    // If no empty slots, do nothing
    if (emptySlots.isEmpty) return;

    // Choose one empty slot at random
    final slotIndex = emptySlots[random.nextInt(emptySlots.length)];
    _spawnAt(slotIndex);
    await Future.delayed(Duration(milliseconds: delayMs));
  }

  void _spawnAt(int slotIndex) {
    final npc = _createRandomNpc();
    final pos = slotPositions[slotIndex].clone();

    npc.position = pos;
    npc.slotIndex = slotIndex;
    npc.stopX = pos.x;

    // Mark slot as used
    slotOccupied[slotIndex] = true;
    activeChars[slotIndex] = npc;

    npc.onTooltipEmpty = () {
      _removeNpcFromSlot(slotIndex);
      Future.delayed(const Duration(milliseconds: 300), () {
        spawnToEmptySlot();
      });
    };

    game.world.add(npc);
  }

  void _removeNpcFromSlot(int slotIndex) {
    final npc = activeChars[slotIndex];
    if (npc == null) return;

    npc.tooltip?.removeFromParent();
    npc.tooltip = null;
    npc.removeFromParent();

    slotOccupied[slotIndex] = false;
    activeChars.remove(slotIndex);
  }

  void startSequence({int delayMs = 2000}) async{
    for (int i = 0; i < slotPositions.length; i++) {
      _spawnAt(i);
      await Future.delayed(Duration(milliseconds: delayMs));
    }
  }

  BaseCharacter _createRandomNpc() {
      final types = [
        MalayCharacter,
        ChineseCharacter,
        IbanCharacter,
        OldManCharacter,
      ];
      final choice = types[random.nextInt(types.length)];

      if (choice == MalayCharacter) return MalayCharacter();
      if (choice == ChineseCharacter) return ChineseCharacter();
      if (choice == IbanCharacter) return IbanCharacter();
      return OldManCharacter();
    }
}