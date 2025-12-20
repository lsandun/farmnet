import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final GoTrueClient _auth;

  AuthRepository(this._auth);

  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;
  User? get currentUser => _auth.currentUser;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<Map<String, dynamic>?> getProfile() async {
    final user = currentUser;
    if (user == null) return null;
    
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      return data;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateUserRole(String role) async {
    final user = currentUser;
    if (user == null) throw Exception('User not logged in');

    await Supabase.instance.client.from('profiles').upsert({
      'id': user.id,
      'role': role,
    });
  }

  Future<void> clearUserRole() async {
    final user = currentUser;
    if (user == null) throw Exception('User not logged in');

    await Supabase.instance.client.from('profiles').update({
      'role': null,
    }).eq('id', user.id);
  }

  Future<AuthResponse> signInWithGoogle() async {
    /// Web Client ID (From Google Cloud Console -> Web Client)
    const webClientId = '433314674210-o6cuu2nclo1r86mu20seu0uu8ssgacme.apps.googleusercontent.com';

    /// Google Sign In is only supported on Android/iOS/Web
    /// On Windows, this plugin throws MissingPluginException.
    /// We must check kIsWeb first because Platform.* throws on Web.
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      throw const AuthException('Google Sign-In is not supported on Desktop in this version.\nPlease use an Android Emulator or Physical Device.');
    }

    /// Google Sign In (Force Android to verify using the Web Client ID)
    final GoogleSignIn googleSignIn = GoogleSignIn(
      serverClientId: webClientId,
      clientId: kIsWeb ? webClientId : null,
    );
    
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw const AuthException('Google Sign-In cancelled');
    }
    
    final googleAuth = await googleUser.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;

    if (accessToken == null) {
      throw const AuthException('No Access Token found.');
    }
    
    if (idToken == null) {
      throw const AuthException('No ID Token found.');
    }

    return Supabase.instance.client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(Supabase.instance.client.auth);
});
