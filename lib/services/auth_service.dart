import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firestore_sync_status.dart';
import 'push_messaging_service.dart';

class AuthException implements Exception {
  const AuthException(
    this.message, {
    this.code,
    this.diagnosticStage,
    this.diagnosticCode,
    this.diagnosticMessage,
    this.diagnosticStackTrace,
  });

  final String message;
  final String? code;
  final String? diagnosticStage;
  final String? diagnosticCode;
  final String? diagnosticMessage;
  final StackTrace? diagnosticStackTrace;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
    this._functions,
    this._preferences,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _googleSignIn =
           googleSignIn ?? googleSignInForPlatform(defaultTargetPlatform);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final SharedPreferences? _preferences;
  final GoogleSignIn _googleSignIn;
  final FirebaseFunctions? _functions;
  static const _googleServerClientId =
      '760131458678-o12l0h1a3huqdvrutfnrrhrgpnrhhb3n.apps.googleusercontent.com';
  static const _googleIosClientIdOverride = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// CLIENT_ID from ios/Runner/GoogleService-Info.plist.
  @visibleForTesting
  static const defaultGoogleIosClientId =
      '760131458678-7s5mdfvtuvfob08t0kapbqff5neqg86i.apps.googleusercontent.com';
  static const _googleIosClientId = _googleIosClientIdOverride == ''
      ? defaultGoogleIosClientId
      : _googleIosClientIdOverride;

  static const _appleCancelCodes = {
    'canceled',
    'cancelled',
    'user-cancelled',
    'web-context-canceled',
    'web-context-cancelled',
    'popup-closed-by-user',
    '1001',
  };

  /// Sign in with Apple is offered where Apple requires it (iOS/macOS apps).
  static bool isAppleSignInAvailable({TargetPlatform? platform}) {
    if (kIsWeb) return false;
    final target = platform ?? defaultTargetPlatform;
    return target == TargetPlatform.iOS || target == TargetPlatform.macOS;
  }

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @visibleForTesting
  static GoogleSignIn googleSignInForPlatform(TargetPlatform platform) =>
      GoogleSignIn(
        clientId:
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS
            ? _googleIosClientId
            : null,
        serverClientId: platform == TargetPlatform.android
            ? _googleServerClientId
            : null,
      );

  Future<UserCredential?> signInWithGoogle() async {
    var stage = 'google.start';
    try {
      final UserCredential credential;
      if (kIsWeb) {
        stage = 'firebase.signInWithPopup';
        credential = await _firebaseAuth.signInWithPopup(GoogleAuthProvider());
      } else {
        if (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.macOS) {
          throw const AuthException(
            'Google Sign-In is not supported on this platform.',
            code: 'google-sign-in-unsupported',
          );
        }

        stage = 'google.signIn';
        final googleAccount = await _googleSignIn.signIn();
        if (googleAccount == null) {
          debugPrint('Google Sign-In was canceled by the user at stage=$stage');
          return null;
        }

        stage = 'google.authentication';
        final googleAuthentication = await googleAccount.authentication;
        final idToken = googleAuthentication.idToken;
        final accessToken = googleAuthentication.accessToken;
        if (idToken == null || idToken.isEmpty) {
          throw const AuthException(
            'Google Sign-In is not configured for this app.',
            code: 'google-sign-in-configuration',
            diagnosticStage: 'google.idToken',
          );
        }

        stage = 'firebase.signInWithCredential';
        credential = await _firebaseAuth.signInWithCredential(
          googleCredential(idToken: idToken, accessToken: accessToken),
        );
      }

      final user = credential.user;
      if (user != null) {
        final isNewUser = credential.additionalUserInfo?.isNewUser ?? false;
        if (isNewUser) {
          await _logSignUp('google');
          unawaited(_createUserProfile(user));
        } else {
          unawaited(_updateGoogleUserIdentity(user));
          unawaited(_recordLoginActivity(user));
        }
      }
      return credential;
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'Google Sign-In platform error: stage=$stage, code=${error.code}, '
        'message=${error.message}, details=${error.details}\n$stackTrace',
      );
      throw AuthException(
        'Google sign-in failed.',
        code: 'google-sign-in-failed',
        diagnosticStage: stage,
        diagnosticCode: error.code,
        diagnosticMessage: error.message ?? error.toString(),
        diagnosticStackTrace: stackTrace,
      );
    } on FirebaseAuthException catch (error, stackTrace) {
      if (error.code == 'popup-closed-by-user') return null;
      debugPrint(
        'Firebase Google credential exchange failed: stage=$stage, '
        'code=${error.code}, message=${error.message}\n$stackTrace',
      );
      if (error.code == 'operation-not-allowed') {
        throw AuthException(
          'Google Sign-In is not configured for this app.',
          code: 'google-sign-in-configuration',
          diagnosticStage: stage,
          diagnosticCode: error.code,
          diagnosticMessage: error.message,
          diagnosticStackTrace: stackTrace,
        );
      }
      throw AuthException(
        _messageForCode(error.code),
        code: error.code,
        diagnosticStage: stage,
        diagnosticCode: error.code,
        diagnosticMessage: error.message,
        diagnosticStackTrace: stackTrace,
      );
    } on AuthException catch (error, stackTrace) {
      debugPrint(
        'Google Sign-In configuration/auth error: code=${error.code}, '
        'stage=${error.diagnosticStage ?? stage}, '
        'message=${error.diagnosticMessage ?? error.message}\n$stackTrace',
      );
      rethrow;
    } on UnsupportedError catch (error, stackTrace) {
      debugPrint(
        'Google Sign-In unavailable: stage=$stage, error=$error\n$stackTrace',
      );
      throw AuthException(
        'Google Sign-In is not supported on this platform.',
        code: 'google-sign-in-unsupported',
        diagnosticStage: stage,
        diagnosticCode: 'UnsupportedError',
        diagnosticMessage: error.toString(),
        diagnosticStackTrace: stackTrace,
      );
    } on Object catch (error, stackTrace) {
      debugPrint('Google Sign-In failed unexpectedly: $error\n$stackTrace');
      throw AuthException(
        'Google Sign-In failed.',
        code: 'google-sign-in-failed',
        diagnosticStage: stage,
        diagnosticCode: error.runtimeType.toString(),
        diagnosticMessage: error.toString(),
        diagnosticStackTrace: stackTrace,
      );
    }
  }

  /// Native Sign in with Apple. FlutterFire generates and hashes the nonce
  /// (SHA-256) through ASAuthorizationController, so Firebase validates it.
  Future<UserCredential?> signInWithApple() async {
    if (!isAppleSignInAvailable()) {
      throw const AuthException(
        'Sign in with Apple is not supported on this platform.',
        code: 'apple-sign-in-unsupported',
      );
    }
    try {
      final credential = await _firebaseAuth.signInWithProvider(
        _appleProvider(),
      );
      final user = credential.user;
      if (user != null) {
        final isNewUser = credential.additionalUserInfo?.isNewUser ?? false;
        if (isNewUser) {
          await _logSignUp('apple');
          unawaited(_createUserProfile(user));
        } else {
          unawaited(_recordLoginActivity(user));
        }
      }
      return credential;
    } on FirebaseAuthException catch (error, stackTrace) {
      if (_isAppleCancel(error.code, error.message)) return null;
      debugPrint(
        'Sign in with Apple failed: code=${error.code}, '
        'message=${error.message}\n$stackTrace',
      );
      throw AuthException(
        _messageForCode(error.code),
        code: error.code,
        diagnosticStage: 'firebase.signInWithProvider.apple',
        diagnosticCode: error.code,
        diagnosticMessage: error.message,
        diagnosticStackTrace: stackTrace,
      );
    } on PlatformException catch (error, stackTrace) {
      if (_isAppleCancel(error.code, error.message)) return null;
      debugPrint(
        'Sign in with Apple platform error: code=${error.code}, '
        'message=${error.message}\n$stackTrace',
      );
      throw AuthException(
        _messageForCode('apple-sign-in-failed'),
        code: 'apple-sign-in-failed',
        diagnosticStage: 'apple.signIn',
        diagnosticCode: error.code,
        diagnosticMessage: error.message,
        diagnosticStackTrace: stackTrace,
      );
    }
  }

  AppleAuthProvider _appleProvider() => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  static bool _isAppleCancel(String code, String? message) {
    if (_appleCancelCodes.contains(code.toLowerCase())) return true;
    final text = (message ?? '').toLowerCase();
    return text.contains('canceled') || text.contains('cancelled');
  }

  /// Permanently deletes the signed-in account and its data (server-side),
  /// revoking the Apple token first when the account uses Sign in with Apple.
  /// Store subscriptions are not cancelled here; users manage them in the store.
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw AuthException(
        _messageForCode('requires-recent-login'),
        code: 'requires-recent-login',
      );
    }
    final usesApple = user.providerData.any(
      (info) => info.providerId == 'apple.com',
    );
    if (usesApple && isAppleSignInAvailable()) {
      try {
        final credential = await user.reauthenticateWithProvider(
          _appleProvider(),
        );
        final authorizationCode =
            credential.additionalUserInfo?.authorizationCode;
        if (authorizationCode != null && authorizationCode.isNotEmpty) {
          await _firebaseAuth.revokeTokenWithAuthorizationCode(
            authorizationCode,
          );
        }
      } on FirebaseAuthException catch (error) {
        if (_isAppleCancel(error.code, error.message)) {
          throw const AuthException(
            'Usuwanie konta zostało anulowane.',
            code: 'canceled',
          );
        }
        throw AuthException(_messageForCode(error.code), code: error.code);
      }
    }
    try {
      final functions = _functions ?? FirebaseFunctions.instance;
      await functions.httpsCallable('deleteMyAccount').call<dynamic>();
    } on FirebaseFunctionsException catch (error, stackTrace) {
      debugPrint(
        'deleteMyAccount failed: code=${error.code}, '
        'message=${error.message}\n$stackTrace',
      );
      throw AuthException(
        _messageForCode('delete-account-failed'),
        code: error.code,
        diagnosticMessage: error.message,
      );
    }
    await PushMessagingService.instance.revokePromoConsent();
    try {
      await _firebaseAuth.signOut();
    } on Object catch (error) {
      debugPrint('Sign-out after account deletion failed: $error');
    }
    try {
      await _googleSignIn.signOut();
    } on Object catch (error) {
      debugPrint('Google sign-out after account deletion failed: $error');
    }
    final preferences = _preferences ?? await SharedPreferences.getInstance();
    await preferences.setBool('is_pro_active', false);
  }

  @visibleForTesting
  static OAuthCredential googleCredential({
    required String idToken,
    required String? accessToken,
  }) =>
      GoogleAuthProvider.credential(idToken: idToken, accessToken: accessToken);

  Future<void> _updateGoogleUserIdentity(User user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        if (user.displayName != null) 'displayName': user.displayName,
        if (user.photoURL != null) 'photoUrl': user.photoURL,
      }, SetOptions(merge: true));
      await FirestoreSyncStatus.recordSuccessfulSync();
    } on Object catch (error, stackTrace) {
      debugPrint('Google user profile refresh failed: $error\n$stackTrace');
    }
  }

  Future<void> _recordLoginActivity(User user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'lastActiveAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on Object catch (error, stackTrace) {
      debugPrint('Login activity update failed: $error\n$stackTrace');
    }
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (credential.user case final user?) {
        unawaited(_recordLoginActivity(user));
      }
      return credential;
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase Auth sign-in failed: code=${error.code}, '
        'message=${error.message}',
      );
      throw AuthException(_messageForCode(error.code), code: error.code);
    }
  }

  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_isTemporaryEmail(normalizedEmail)) {
      throw const AuthException(
        'Użyj stałego adresu e-mail, aby utworzyć konto.',
      );
    }

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await _logSignUp('email');
        await user.sendEmailVerification();
        await _createUserProfile(user);
      }
      return credential;
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase Auth registration failed: code=${error.code}, '
        'message=${error.message}',
      );
      throw AuthException(_messageForCode(error.code), code: error.code);
    }
  }

  Future<void> _logSignUp(String signUpMethod) async {
    try {
      await FirebaseAnalytics.instance.logSignUp(signUpMethod: signUpMethod);
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Firebase Analytics sign-up event failed: method=$signUpMethod, '
        'error=$error\n$stackTrace',
      );
    }
  }

  bool _isTemporaryEmail(String email) {
    const blockedDomains = {
      '10minutemail.com',
      '10minutemail.net',
      'dispostable.com',
      'guerrillamail.com',
      'maildrop.cc',
      'mailinator.com',
      'inboxkitten.com',
      'sharklasers.com',
      'temp-mail.org',
      'tempmail.com',
      'tempmail.dev',
      'yopmail.com',
    };
    final atIndex = email.lastIndexOf('@');
    return atIndex == -1 ||
        blockedDomains.contains(email.substring(atIndex + 1));
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase Auth password reset failed: code=${error.code}, '
        'message=${error.message}',
      );
      throw AuthException(_messageForCode(error.code), code: error.code);
    }
  }

  Future<void> signOut() async {
    try {
      // While still signed in: the rules only let the owner drop the token.
      await PushMessagingService.instance.unregisterDevice();
      await _firebaseAuth.signOut();
      try {
        await _googleSignIn.signOut();
      } on Object catch (error, stackTrace) {
        debugPrint('Google Sign-In sign-out failed: $error\n$stackTrace');
      }
      final preferences = _preferences ?? await SharedPreferences.getInstance();
      await preferences.setBool('is_pro_active', false);
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'Firebase Auth sign-out failed: code=${error.code}, '
        'message=${error.message}',
      );
      throw AuthException(_messageForCode(error.code), code: error.code);
    }
  }

  Future<void> _createUserProfile(User user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'isPro': false,
        'successfulReferralsCount': 0,
        'subscriptionStatus': 'free',
        'hasUsedTrial': false,
        'has_used_trial_v1': false,
        'createdAt': FieldValue.serverTimestamp(),
        'lastActiveAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await FirestoreSyncStatus.recordSuccessfulSync();
    } catch (error) {
      debugPrint('Firestore user profile creation failed: $error');
    }
  }

  String _messageForCode(String code) {
    switch (code) {
      case 'google-sign-in-configuration':
        return 'Google Sign-In is not configured for this app.';
      case 'google-sign-in-unsupported':
        return 'Google Sign-In is not supported on this platform.';
      case 'google-sign-in-failed':
        return 'Google Sign-In failed. Try again.';
      case 'apple-sign-in-unsupported':
        return 'Logowanie przez Apple nie jest dostępne na tej platformie.';
      case 'apple-sign-in-failed':
        return 'Logowanie przez Apple nie powiodło się. Spróbuj ponownie.';
      case 'delete-account-failed':
        return 'Nie udało się usunąć konta. Spróbuj ponownie później.';
      case 'invalid-email':
        return 'Podany adres e-mail jest nieprawidłowy.';
      case 'user-disabled':
        return 'To konto zostało wyłączone.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Nieprawidłowy e-mail lub hasło.';
      case 'wrong-password':
        return 'Nieprawidłowe hasło.';
      case 'email-already-in-use':
        return 'Konto z tym adresem e-mail już istnieje.';
      case 'weak-password':
        return 'Hasło jest zbyt słabe. Użyj co najmniej 6 znaków.';
      case 'operation-not-allowed':
        return 'Logowanie e-mailem jest obecnie niedostępne.';
      case 'too-many-requests':
        return 'Zbyt wiele prób. Spróbuj ponownie za chwilę.';
      case 'network-request-failed':
        return 'Brak połączenia z internetem. Sprawdź sieć i spróbuj ponownie.';
      case 'requires-recent-login':
        return 'Zaloguj się ponownie, aby wykonać tę operację.';
      default:
        return 'Wystąpił problem z autoryzacją. Spróbuj ponownie.';
    }
  }
}
