import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';

/// The user closed the Google or Apple sheet. Not an error worth showing.
class SignInCancelled implements Exception {}

/// Native Google and Apple sign-in, handed to Supabase as an ID token.
///
/// A random nonce guards each ID token: its SHA-256 goes to Google or Apple, which put it in the
/// token, and the raw value goes to Supabase, which hashes it and checks they match. Apple gets a
/// fresh one per sign-in. google_sign_in takes its nonce once, in `initialize`, which may only be
/// called once per app run, so Google's nonce lasts for the run.
class AuthService {
  AuthService(this._supabase);

  final SupabaseClient _supabase;
  Future<String>? _googleReady;

  /// Initializes google_sign_in on first use and returns the raw nonce it was given.
  Future<String> _initGoogle() => _googleReady ??= () async {
        final rawNonce = _nonce();
        await GoogleSignIn.instance.initialize(
          clientId: _isIOS ? Config.googleIosClientId : null,
          serverClientId: Config.googleWebClientId,
          nonce: _sha256(rawNonce),
        );
        return rawNonce;
      }();

  /// Apple sign-in is offered on iOS only; App Store rules require it there once Google is offered.
  static bool get offersApple => _isIOS;

  static bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> signInWithGoogle() async {
    final rawNonce = await _initGoogle();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate(scopeHint: const ['email', 'profile']);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw SignInCancelled();
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const AuthException('Google did not return an ID token');
    await _supabase.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: idToken, nonce: rawNonce);
  }

  Future<void> signInWithApple() async {
    final rawNonce = _nonce();
    final AuthorizationCredentialAppleID credential;
    try {
      credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: _sha256(rawNonce),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) throw SignInCancelled();
      rethrow;
    }
    final idToken = credential.identityToken;
    if (idToken == null) throw const AuthException('Apple did not return an ID token');
    await _supabase.auth.signInWithIdToken(provider: OAuthProvider.apple, idToken: idToken, nonce: rawNonce);

    // Apple sends the name only on the very first sign-in, so keep it while we have it.
    final name = [credential.givenName, credential.familyName].whereType<String>().join(' ').trim();
    if (name.isNotEmpty) {
      await _supabase.auth.updateUser(UserAttributes(data: {'full_name': name}));
    }
  }

  /// For the store reviewers' accounts, which are made by hand in Supabase (see `supabase/review`).
  /// Nobody else has a password, and the app can't create an account with one.
  Future<void> signInWithPassword(String email, String password) =>
      _supabase.auth.signInWithPassword(email: email.trim(), password: password);

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    // Forget the Google account too, so the next sign-in offers the account picker.
    if (_googleReady != null) await GoogleSignIn.instance.signOut();
  }

  /// Someone who signs in with Apple confirms once more with Apple, which gives a one-time code. The
  /// server uses it to end the app's access to their Apple account. Null when there is nothing to
  /// end, or no way to on this phone.
  Future<String?> appleCodeForDeletion() async {
    final providers = _supabase.auth.currentUser?.appMetadata['providers'];
    if (!_isIOS || providers is! List || !providers.contains('apple')) return null;
    try {
      return (await SignInWithApple.getAppleIDCredential(scopes: const [])).authorizationCode;
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) throw SignInCancelled();
      return null;
    }
  }

  /// Ends the session on this phone only, for an account that no longer exists.
  Future<void> signOutHere() async {
    try {
      // Also withdraws the access given to Google, when it was used since the app started.
      if (_googleReady != null) await GoogleSignIn.instance.disconnect();
    } catch (_) {}
    await _supabase.auth.signOut(scope: SignOutScope.local);
  }

  static String _nonce([int length = 32]) {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  static String _sha256(String input) => sha256.convert(utf8.encode(input)).toString();
}
