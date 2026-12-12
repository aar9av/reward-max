import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'local_cache_service.dart';

class AuthService {
  final FirebaseAuth? _firebaseAuth;
  final GoogleSignIn? _googleSignIn;
  final LocalCacheService? _localCache;

  AuthService(this._firebaseAuth, this._googleSignIn, [this._localCache]);

  bool get isFirebaseConfigured => _firebaseAuth != null;

  Stream<User?> get authStateChanges =>
      _firebaseAuth?.authStateChanges() ?? Stream<User?>.value(null);

  User? get currentUser => _firebaseAuth?.currentUser;

  Future<UserCredential?> signInWithGoogle() async {
    final auth = _firebaseAuth;
    if (auth == null) {
      throw StateError(
        'Firebase is not configured for this build. Use Interactive Preview or run flutterfire configure.',
      );
    }

    if (kIsWeb) {
      return auth.signInWithPopup(GoogleAuthProvider());
    }

    if (defaultTargetPlatform == TargetPlatform.windows) {
      throw UnsupportedError(
        'Google Sign-In popup is not natively supported on Windows desktop without a custom OAuth loopback; use Interactive Preview or configure OAuth.',
      );
    }

    final googleSignIn = _googleSignIn;
    if (googleSignIn == null) return null;

    final googleAccount = await googleSignIn.signIn();
    if (googleAccount == null) {
      return null;
    }

    final googleAuth = await googleAccount.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _localCache?.clearAllUserCaches();
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.windows) {
      await _googleSignIn?.signOut();
    }
    await _firebaseAuth?.signOut();
  }
}
