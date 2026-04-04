import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthResultStatus {
  success,
  pendingConfirmation,
  failure,
}

class AuthResult {
  AuthResult({
    required this.status,
    this.message,
  });

  final AuthResultStatus status;
  final String? message;
}

class UserProfile {
  const UserProfile({
    required this.userId,
    required this.email,
    required this.username,
  });

  final String userId;
  final String email;
  final String username;
}

class SupabaseBackend {
  SupabaseBackend._(this._client);

  static const String mediaBucket = 'media';
  final SupabaseClient _client;

  static Future<SupabaseBackend> createFromEnv() async {
    final url = dotenv.env['SUPABASE_URL'] ?? '';
    final anonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'Missing Supabase config. Add SUPABASE_URL and SUPABASE_ANON_KEY to .env',
      );
    }

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );

    return SupabaseBackend._(Supabase.instance.client);
  }

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<UserProfile?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) {
      return null;
    }

    final profileRow = await _client
        .from('profiles')
        .select('username, email')
        .eq('id', user.id)
        .maybeSingle();

    final username = profileRow?['username']?.toString() ??
        user.userMetadata?['username']?.toString() ??
        user.email?.split('@').first ??
        'User';
    final email = profileRow?['email']?.toString() ?? user.email ?? '';

    return UserProfile(
      userId: user.id,
      email: email,
      username: username,
    );
  }

  Future<AuthResult> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
        },
      );

      if (response.user == null) {
        return AuthResult(
          status: AuthResultStatus.failure,
          message: 'Account creation failed.',
        );
      }

      if (response.session == null) {
        return AuthResult(
          status: AuthResultStatus.pendingConfirmation,
          message: 'Check your email and confirm the account before signing in.',
        );
      }

      return AuthResult(status: AuthResultStatus.success);
    } on AuthException catch (error) {
      return AuthResult(
        status: AuthResultStatus.failure,
        message: error.message,
      );
    } catch (error) {
      return AuthResult(
        status: AuthResultStatus.failure,
        message: error.toString(),
      );
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return AuthResult(
          status: AuthResultStatus.failure,
          message: 'Sign in failed.',
        );
      }

      return AuthResult(status: AuthResultStatus.success);
    } on AuthException catch (error) {
      return AuthResult(
        status: AuthResultStatus.failure,
        message: error.message,
      );
    } catch (error) {
      return AuthResult(
        status: AuthResultStatus.failure,
        message: error.toString(),
      );
    }
  }

  Future<void> signOut() {
    return _client.auth.signOut();
  }

  Future<List<Map<String, dynamic>>> loadLessons(String userId) async {
    final row = await _loadUserState(userId);
    final lessons = row?['lessons'] as List<dynamic>? ?? const [];
    return lessons
        .map((entry) => Map<String, dynamic>.from(entry as Map))
        .toList();
  }

  Future<void> saveLessons(String userId, List<Map<String, dynamic>> lessons) {
    return _upsertUserState(userId, {
      'lessons': lessons,
    });
  }

  Future<List<Map<String, dynamic>>> loadFlashdecks(String userId) async {
    final row = await _loadUserState(userId);
    final flashdecks = row?['flashdecks'] as List<dynamic>? ?? const [];
    return flashdecks
        .map((entry) => Map<String, dynamic>.from(entry as Map))
        .toList();
  }

  Future<void> saveFlashdecks(
    String userId,
    List<Map<String, dynamic>> flashdecks,
  ) {
    return _upsertUserState(userId, {
      'flashdecks': flashdecks,
    });
  }

  Future<Map<String, dynamic>?> loadReadingState(String userId) async {
    final row = await _loadUserState(userId);
    final readingState = row?['reading_state'];
    if (readingState == null) {
      return null;
    }

    return Map<String, dynamic>.from(readingState as Map);
  }

  Future<void> saveReadingState(String userId, Map<String, dynamic> state) {
    return _upsertUserState(userId, {
      'reading_state': state,
    });
  }

  Future<Map<String, int>> loadWeeklyReviews(String userId) async {
    final row = await _loadUserState(userId);
    final rawCounts = row?['weekly_reviews'];
    if (rawCounts == null) {
      return {};
    }

    return Map<String, dynamic>.from(rawCounts as Map).map(
      (key, value) => MapEntry(key, (value as num).toInt()),
    );
  }

  Future<void> saveWeeklyReviews(String userId, Map<String, int> reviewCounts) {
    return _upsertUserState(userId, {
      'weekly_reviews': reviewCounts,
    });
  }

  Future<String> uploadMedia({
    required String userId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final sanitizedName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';

    await _client.storage.from(mediaBucket).uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(upsert: false),
    );

    return path;
  }

  Future<Map<String, dynamic>?> _loadUserState(String userId) async {
    final row = await _client
        .from('user_state')
        .select('lessons, flashdecks, reading_state, weekly_reviews')
        .eq('user_id', userId)
        .maybeSingle();

    if (row == null) {
      return null;
    }

    return Map<String, dynamic>.from(row);
  }

  Future<void> _upsertUserState(String userId, Map<String, dynamic> patch) {
    return _client.from('user_state').upsert(
      {
        'user_id': userId,
        ...patch,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'user_id',
    );
  }
}

