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
                    //resume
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
                    //guideline
                    ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text(
                                "Guideline",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              content: const SingleChildScrollView(
                                child: Text(
                                  """
Welcome to Cooking Game!

🎮 How to Play:
1. Click "shop" on the top right to buy ingredients, you can pause the game. 
2. Click chilli and garlic to chop them. 
3. Make sure you click the targeted item first before you click the ingredients.
4. Put chopped chilli, garlic and oil into the pan. 
5. Then click belacan, then midin, then add sugar and salt. 
6. Now click the plate first and click rice, then click plate and click cooked midin. 
7. Click any NPC first then click their requested item. 
8. Rinse and repeat.
9. Have fun.

🍳 Cooking:
• Put the correct ingredients into the pan.
• Wait until the food is completed.
• Serve the finished dish to the NPC.

👥 Customers:
• Satisfy customers before they leave.
• If too many customers are unhappy, the round will fail.

💰 Money:
• Earn money by successfully serving customers.
• Use money to buy useful items from the shop.

🏆 Round Progress:
• Complete the round requirements to unlock the next round.

Good luck and have fun cooking!
              """,
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              // actions: [
                              //   TextButton(
                              //     onPressed: () {
                              //       Navigator.pop(context);
                              //     },
                              //     child: const Text(
                              //       "Close",
                              //       style: TextStyle(
                              //         color: Colors.black,
                              //       ),
                              //     ),
                              //   ),
                              // ],
                            );
                          },
                        );
                      },
                      child: const Text(
                        "Guideline",
                        style: TextStyle(
                          color: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    //restart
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
                    //end game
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
          'Tutorial': (context, game) {
            return Center(
              child: AlertDialog(
                title: const Text(
                  "Guideline",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: const SingleChildScrollView(
                  child: Text(
                    """
Welcome to Cooking Game!

🎮 How to Play:
1. Click "shop" on the top right to buy ingredients, you can pause the game. 
2. Click chilli and garlic to chop them. 
3. Make sure you click the targeted item first before you click the ingredients.
4. Put chopped chilli, garlic and oil into the pan. 
5. Then click belacan, then midin, then add sugar and salt. 
6. Now click the plate first and click rice, then click plate and click cooked midin. 
7. Click any NPC first then click their requested item. 
8. Rinse and repeat.
9. Have fun.

🍳 Cooking:
• Put the correct ingredients into the pan.
• Wait until the food is completed.
• Serve the finished dish to the NPC.

👥 Customers:
• Satisfy customers before they leave.
• If too many customers are unhappy, the round will fail.

💰 Money:
• Earn money by successfully serving customers.
• Use money to buy useful items from the shop.

🏆 Round Progress:
• Complete the round requirements to unlock the next round.

Good luck and have fun cooking!
              """,
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      final g = game as CookingGame;

                      g.overlays.remove('Tutorial');
                      g.resumeEngine();
                    },
                    child: const Text(
                      "Start Game",
                      style: TextStyle(
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              )
            );
          },
        },
      ),
    );
  }
}
