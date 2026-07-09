import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import '../main_menu/main_menu_screen.dart';
import 'cooking_game.dart';
import 'inventory_shop.dart';

class GameScreen extends StatefulWidget {
  final String username;
  final String role;

  const GameScreen({
    super.key,
    required this.username,
    required this.role
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    // FORCE LANDSCAPE MODE
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Restore system UI when leaving game
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    // RESTORE PORTRAIT MODE WHEN EXITING
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget(
        game: CookingGame(username: widget.username),
        overlayBuilderMap: {
          'InventoryMenu': (context, game) {
            final g = game as CookingGame;
            return InventoryShop(game: g);
          },
          'RoundFailed': (context, game) {
            final g = game as CookingGame;

            return Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "ROUND FAILED",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: () {
                        g.restartGame();
                      },
                      child: const Text(
                          "Restart",
                        style: TextStyle(
                          color: Colors.black
                        ),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
          'RoundCompleted': (context, game) {
            final g = game as CookingGame;

            return Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "ROUND COMPLETED",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: () {
                        g.restartGame();
                      },
                      child: const Text(
                        "Next",
                        style: TextStyle(
                            color: Colors.black
                        ),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
          'PauseMenu': (context, game) {
            final g = game as CookingGame;

            return Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "GAME PAUSED",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: () {
                        g.overlays.remove('PauseMenu');
                        g.resumeEngine();
                      },
                      child: const Text(
                          "Resume",
                        style: TextStyle(
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        g.restartGame();
                      },
                      child: const Text(
                          "Restart",
                        style: TextStyle(
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        g.overlays.remove('PauseMenu');
                        g.pauseEngine();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MainMenuScreen(
                              username: widget.username,
                              role: widget.role,
                            ),
                          ),
                        ); // exit game screen
                      },
                      child: const Text(
                          "End Game",
                        style: TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        },
      ),
    );
  }
}
