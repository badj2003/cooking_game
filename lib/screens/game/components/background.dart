import 'package:flame/components.dart';
import 'package:flame/flame.dart';

class BackgroundComponent extends SpriteComponent {
  final Vector2 screenSize;

  BackgroundComponent(this.screenSize);

  @override
  Future<void> onLoad() async {
    // Load the sprite directly from the image
    final image = await Flame.images.load('sprites/background.png');
    sprite = Sprite(
      image,
    );

    // Set anchor, size, and position, priority
    priority = 0;
    anchor = Anchor.topLeft;
    double scale = (screenSize.x * 0.5) / 850; // 850 = original sprite width
    size = Vector2(1320 * scale, 280 * scale);
    position = Vector2(0, 0); // place relative to screen bottom
  }
}
