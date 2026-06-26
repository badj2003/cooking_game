import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:untitled/screens/game/game_screen.dart';
import 'package:untitled/screens/login_signup/login_signup_screen.dart';
import 'package:untitled/screens/main_menu/widgets/leader_boards.dart';
import 'package:untitled/screens/main_menu/widgets/round_settings.dart';

class MainMenuScreen extends StatefulWidget {

  final String username;
  final String role;

  const MainMenuScreen({
    super.key,
    required this.username,
    required this.role,
  });

  @override
  State<MainMenuScreen> createState() =>
      _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // PLAY
  void playGame() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(username: widget.username, role: widget.role,),
      ),
    );
  }

  // ADMIN SETTINGS
  void openSettings() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RoundSettingsPage(username: widget.username, role: widget.role,),
      ),
    );
  }

  // LEADERBOARD
  void leaderboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LeaderBoardsPage(username: widget.username, role: widget.role,),
      ),
    );
  }

  // LOGOUT
  void logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginSignupScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND
          Positioned.fill(
            child: Image.asset(
              "assets/images/MENU_BG.jpg",
              fit: BoxFit.cover,
            ),
          ),
          // DARK OVERLAY
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),
          // CONTENT
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // BACKGROUND TEXT
                Positioned(
                  child: Image.asset(
                    "assets/images/TEXT_BG.png",
                    height: 200,
                  ),
                ),
                // WELCOME TEXT
                Text(
                  "Welcome ${widget.username}",
                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                // ROLE BUTTON
                SizedBox(
                  width: 220,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      if (widget.role == "admin") {
                        openSettings();
                      } else {
                        playGame();
                      }
                    },
                    child: Text(
                      widget.role == "admin"
                          ? "Settings"
                          : "Play",
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // LEADERBOARD
                SizedBox(
                  width: 220,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: leaderboard,
                    child: const Text("Leaderboard"),
                  ),
                ),
                const SizedBox(height: 20),
                // LOGOUT
                SizedBox(
                  width: 220,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: logout,
                    child: const Text("Logout"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}