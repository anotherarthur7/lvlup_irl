// ============================================================================
// Файл: lib/services/supabase_service.dart
// Назначение: Инициализация и предоставление доступа к Supabase клиенту
// ============================================================================
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

/// Сервис для работы с Supabase
/// Реализован как синглтон (один экземпляр на всё приложение).
/// Отвечает за инициализацию Supabase SDK и предоставление доступа к клиенту.
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _initialized = false;
  
  // Добавляем геттер для доступа к клиенту
  SupabaseClient get client => Supabase.instance.client;

  Future<void> initialize() async {
    if (_initialized) return;
    
    await Supabase.initialize(
      url: const String.fromEnvironment('SUPABASE_URL',
        defaultValue: 'https://your-mobile-project.supabase.co'),
      anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY',
        defaultValue: 'your-anon-key'),
    );
    _initialized = true;
    debugPrint('✅ Supabase initialized');
  }
}