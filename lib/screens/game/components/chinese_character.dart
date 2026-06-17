import 'package:flame/components.dart';
import 'package:flame/flame.dart';

import 'base_charater.dart';

class ChineseCharacter extends BaseCharacter {
  ChineseCharacter({Vector2? startSize}) : super(startSize: startSize);

  @override
  Future<void> loadAnimations() async {
    // walk
    final frames = ['frame1.png', 'frame2.png', 'frame3.png'];
    final sprites = <Sprite>[];
    for (final f in frames) {
      final img = await Flame.images.load('chinese/$f');
      sprites.add(Sprite(img));
    }
    walkAnimation = SpriteAnimation.spriteList(sprites, stepTime: 0.1);

    // frontal
    final imgFront = await Flame.images.load('chinese/frontal.png');
    frontalAnimation = SpriteAnimation.spriteList([Sprite(imgFront)], stepTime: 1);

    // starting position
    position = Vector2(-50, 180); // left side
  }
}
