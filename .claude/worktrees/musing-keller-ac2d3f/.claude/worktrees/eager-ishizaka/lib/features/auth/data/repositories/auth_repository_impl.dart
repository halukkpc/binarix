import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:binarix/features/auth/domain/entities/app_user.dart';
import 'package:binarix/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  const AuthRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn;

  @override
  Stream<AppUser?> get authStateChanges => _firebaseAuth.authStateChanges().map(
        (user) => user == null ? null : _toAppUser(user),
      );

  @override
  Future<AppUser> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google Sign-In iptal edildi');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final result = await _firebaseAuth.signInWithCredential(credential);
    final user = result.user;
    if (user == null) throw Exception('Firebase kullanıcısı alınamadı');

    return _toAppUser(user);
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  AppUser _toAppUser(User user) => AppUser(
        uid: user.uid,
        displayName: user.displayName ?? 'Oyuncu',
        email: user.email ?? '',
        photoUrl: user.photoURL,
      );
}
