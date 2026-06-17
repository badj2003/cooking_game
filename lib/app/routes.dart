// import '../screens/main_menu/main_menu_screen.dart';
import 'package:untitled/screens/login_signup/login_signup_screen.dart';

import '../screens/game/game_screen.dart';

class Routes {
  static const mainMenu = '/';
  static const game = '/game';
  static const login_signup = 'login_signup';

  static final map = {
    login_signup: (_) => const LoginSignupScreen(),
  };
}
