import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'login_page.dart';
import 'home_page.dart';
import 'fav_page.dart';

final router = GoRouter(
  initialLocation: '/login',

  refreshListenable: AuthService.instance,

  redirect: (context, state) {
    final isLoggedIn = AuthService.instance.currentUser != null;
    final isLoginPage = state.matchedLocation == '/login';

    if (!isLoggedIn && !isLoginPage) {
      return '/login';
    }

    if (isLoggedIn && isLoginPage) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/fav',
      builder: (context, state) => const FavPage(),
    ),
  ],
);