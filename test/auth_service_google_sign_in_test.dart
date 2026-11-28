import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:akwarium/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Google Sign-In 6.x is configured with the Android server client ID', () {
    const serverClientId =
        '760131458678-o12l0h1a3huqdvrutfnrrhrgpnrhhb3n.apps.googleusercontent.com';
    final googleSignIn = AuthService.googleSignInForPlatform(
      TargetPlatform.android,
    );

    expect(googleSignIn, isA<GoogleSignIn>());
    expect(googleSignIn.serverClientId, serverClientId);
  });

  test('Google credential contains both authentication tokens', () {
    final credential = AuthService.googleCredential(
      idToken: 'id-token',
      accessToken: 'access-token',
    );

    expect(credential, isA<OAuthCredential>());
    expect(credential.idToken, 'id-token');
    expect(credential.accessToken, 'access-token');
  });
}
