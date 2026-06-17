import 'package:flame/components.dart';
import 'package:flame/flame.dart';

class TableComponent extends SpriteComponent {
  final Vector2 screenSize;

  TableComponent(this.screenSize);

  @override
  Future<void> onLoad() async {
    // Load the sprite directly from the image
    final image = await Flame.images.load('sprites/table1.png');
    sprite = Sprite(
      image,
    );

    // Set anchor, size, and position
    priority = 3;
    anchor = Anchor.bottomLeft;
    double scale = (screenSize.x * 0.5) / 850; // 850 = original sprite width
    size = Vector2(1320 * scale, 420 * scale);
    position = Vector2(0, 400); // place relative to screen bottom
  }
}
