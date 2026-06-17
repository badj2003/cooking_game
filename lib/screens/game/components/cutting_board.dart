import 'package:flame/components.dart';
import 'package:flame/flame.dart';

class CuttingBoard extends SpriteComponent {
  final Vector2 screenSize;
  final Vector2 item_position;

  CuttingBoard(this.screenSize, this.item_position);

  @override
  Future<void> onLoad() async {
    // Load the sprite directly from the image
    final image = await Flame.images.load('sprites/cutting_board.png');
    sprite = Sprite(
      image,
    );

    // Set anchor, size, and position, priority
    priority = 4;
    anchor = Anchor.topLeft;
    size = Vector2(48*2.9, 24*2.9);
    position = item_position; // place relative to screen bottom
  }
}
