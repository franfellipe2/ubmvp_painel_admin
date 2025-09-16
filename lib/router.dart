import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'providers.dart';
import 'features/auth/login_page.dart';
import 'features/shell/dashboard_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Atualiza o GoRouter quando o estado de auth mudar
  final authStream = ref.watch(authStateChangesProvider).asData?.value;
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/', builder: (_, __) => const DashboardPage()),
    ],
    redirect: (context, state) {
      final isLoggedIn = authStream != null;
      final isLoggingIn = state.matchedLocation == '/login';
      if (!isLoggedIn) return isLoggingIn ? null : '/login';
      if (isLoggedIn && isLoggingIn) return '/';
      return null;
    },
    // Faz o router "escutar" mudanças do FirebaseAuth
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
  );
});

/// Helper: notifica o GoRouter quando um Stream emite eventos
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
