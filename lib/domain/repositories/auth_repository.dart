import '../entities/user_entity.dart';

abstract class AuthRepository {
  Stream<UserEntity?> get authStateChanges;
  UserEntity? get currentUser;

  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<UserEntity> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  });

  Future<UserEntity> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<void> updateUserProfile({
    String? name,
    String? photoUrl,
    String? preferredLanguage,
    String? preferredTheme,
  });
}
