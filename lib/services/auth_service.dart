// ============================================================================
// Файл: lib/services/auth_service.dart
// Назначение: Аутентификация пользователя через Supabase
// ============================================================================
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Сервис для аутентификации пользователей
/// Предоставляет методы для:
/// - Регистрации нового пользователя (signUp)
/// - Входа в существующий аккаунт (signIn)
/// - Выхода из аккаунта (signOut)
/// - Получения текущего пользователя (getCurrentUser)
/// - Подписки на изменения состояния аутентификации (authStateChanges)
class AuthService {
  final SupabaseService _supabaseService = SupabaseService();
  
  // Исправлено: используем getter из SupabaseService
  SupabaseClient get _client => _supabaseService.client;  // ← client, не supabase

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<User?> getCurrentUser() async {
    return _client.auth.currentUser;
  }

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}