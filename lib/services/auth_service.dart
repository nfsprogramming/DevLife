import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthService {
  static const String _sessionKey = 'devlife_auth_user_session';
  static const String _serverClientId =
      '219857635618-7tg7c5s1rpe3t1v358sh67qt1scae7bm.apps.googleusercontent.com';
  bool _isGoogleInitialized = false;

  Future<void> _ensureInitialized() async {
    if (!_isGoogleInitialized) {
      try {
        await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
        _isGoogleInitialized = true;
      } catch (e) {
        debugPrint('GoogleSignIn.instance.initialize error: $e');
      }
    }
  }

  /// Load existing active session from SharedPreferences
  Future<UserModel?> getSavedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_sessionKey);
      if (userJson != null && userJson.isNotEmpty) {
        final Map<String, dynamic> data = jsonDecode(userJson);
        return UserModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('Error retrieving saved user session: $e');
    }
    return null;
  }

  /// Real Google Sign-In using google_sign_in SDK v7+
  Future<UserModel?> signInWithRealGoogle() async {
    await _ensureInitialized();
    try {
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();

      final user = UserModel(
        id: account.id,
        name: account.displayName ?? 'Google Developer',
        email: account.email,
        photoUrl: account.photoUrl,
        authProvider: 'google',
        loginTimestamp: DateTime.now().millisecondsSinceEpoch,
      );

      await _persistUser(user);
      return user;
    } catch (e) {
      debugPrint('Real Google Sign-In error: $e');
      rethrow;
    }
  }

  /// Instant Simulated / Sandbox Google Sign-In (ideal for desktop testing or offline dev)
  Future<UserModel> signInWithSimulatedGoogle({
    String name = 'NFS Programming',
    String email = 'mohammed.nifras.000555@gmail.com',
    String? photoUrl,
    Duration delay = const Duration(milliseconds: 650),
  }) async {
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }

    final user = UserModel(
      id: 'goog_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      photoUrl: photoUrl,
      authProvider: 'google',
      loginTimestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await _persistUser(user);
    return user;
  }

  /// Sign out current Google session and clear persistence
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('Error signing out from Google SDK: $e');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (e) {
      debugPrint('Error clearing session from SharedPreferences: $e');
    }
  }

  Future<void> _persistUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
    } catch (e) {
      debugPrint('Error saving user session: $e');
    }
  }
}
