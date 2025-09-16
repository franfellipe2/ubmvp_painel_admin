import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Stream de auth (null = deslogado; User = logado)
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// User atual (conveniência)
final currentUserProvider = Provider<User?>((ref) {
  return ref
      .watch(authStateChangesProvider)
      .maybeWhen(data: (u) => u, orElse: () => null);
});
