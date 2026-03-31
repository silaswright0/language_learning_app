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
    this.username,
    this.email,
    this.userId,
  });

  final AuthResultStatus status;
  final String? message;
  final String? username;
  final String? email;
  final String? userId;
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
    await dotenv.load(fileName: '.env', isOptional: true);

    const definedUrl = String.fromEnvironment('SUPABASE_URL');
    const definedAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    final url = definedUrl.isNotEmpty ? definedUrl : (dotenv.env['SUPABASE_URL'] ?? '');
    final anonKey = definedAnonKey.isNotEmpty
        ? definedAnonKey
        : (dotenv.env['SUPABASE_ANON_KEY'] ?? '');

    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'Missing Supabase config. Set SUPABASE_URL and SUPABASE_ANON_KEY in .env or pass them via --dart-define.',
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

    return _loadProfile(user);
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

      final user = response.user;
      if (user == null) {
        return AuthResult(
          status: AuthResultStatus.failure,
          message: 'Account creation failed.',
        );
      }

      if (response.session != null) {
        await _upsertProfile(
          userId: user.id,
          username: username,
          email: email,
        );
      }

      if (response.session == null) {
        return AuthResult(
          status: AuthResultStatus.pendingConfirmation,
          message: 'Check your email and confirm the account before signing in.',
          username: username,
          email: email,
          userId: user.id,
        );
      }

      return AuthResult(
        status: AuthResultStatus.success,
        username: username,
        email: email,
        userId: user.id,
      );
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

      final user = response.user;
      if (user == null) {
        return AuthResult(
          status: AuthResultStatus.failure,
          message: 'Sign in failed.',
        );
      }

      final profile = await _loadProfile(user);
      await _upsertProfile(
        userId: profile.userId,
        username: profile.username,
        email: profile.email,
      );
      return AuthResult(
        status: AuthResultStatus.success,
        username: profile.username,
        email: profile.email,
        userId: profile.userId,
      );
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
    final decks = row?['flashdecks'] as List<dynamic>? ?? const [];
    return decks
        .map((entry) => Map<String, dynamic>.from(entry as Map))
        .toList();
  }

  Future<void> saveFlashdecks(String userId, List<Map<String, dynamic>> flashdecks) {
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

  Future<String> uploadMedia({
    required String userId,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final sanitizedName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final filePath = '$userId/${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';

    await _client.storage.from(mediaBucket).uploadBinary(
      filePath,
      bytes,
      fileOptions: const FileOptions(upsert: false),
    );

    return filePath;
  }

  Future<UserProfile> _loadProfile(User user) async {
    final profileRow = await _client
        .from('profiles')
        .select('username, email')
        .eq('id', user.id)
        .maybeSingle();

    final metadata = user.userMetadata ?? const {};
    final username = profileRow?['username']?.toString() ??
        metadata['username']?.toString() ??
        user.email?.split('@').first ??
        'User';
    final email = profileRow?['email']?.toString() ?? user.email ?? '';

    return UserProfile(
      userId: user.id,
      email: email,
      username: username,
    );
  }

  Future<void> _upsertProfile({
    required String userId,
    required String username,
    required String email,
  }) {
    return _client.from('profiles').upsert(
      {
        'id': userId,
        'username': username,
        'email': email,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'id',
    );
  }

  Future<Map<String, dynamic>?> _loadUserState(String userId) async {
    final row = await _client
        .from('user_state')
        .select('lessons, flashdecks, reading_state')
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
