import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasources/firestore_datasource.dart';
import '../../../../data/repositories/auth_repository_impl.dart';
import '../../../../domain/entities/user_entity.dart';
import '../../../../domain/repositories/auth_repository.dart';

final firestoreDataSourceProvider = Provider<FirestoreDataSource>((ref) {
  return FirestoreDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

final authStateChangesProvider = StreamProvider<UserEntity?>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
});

class CurrentUserNotifier extends Notifier<UserEntity?> {
  StreamSubscription<UserEntity?>? _subscription;

  @override
  UserEntity? build() {
    final authRepo = ref.watch(authRepositoryProvider);
    _subscription?.cancel();
    // Mirror the auth backend: Firebase restores sessions asynchronously on
    // app launch, demo mode only emits on explicit sign-in/out actions.
    final subscription = authRepo.authStateChanges.listen((user) {
      state = user;
    });
    _subscription = subscription;
    ref.onDispose(() => subscription.cancel());
    return authRepo.currentUser;
  }

  void setUser(UserEntity? user) {
    state = user;
  }
}

final currentUserProvider = NotifierProvider<CurrentUserNotifier, UserEntity?>(
  CurrentUserNotifier.new,
);
