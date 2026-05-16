import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Мок для SharedPreferences
class MockSharedPreferences extends Mock implements SharedPreferences {}

// Мок для SupabaseClient
class MockSupabaseClient extends Mock implements SupabaseClient {}

// Мок для GoTrueClient
class MockGoTrueClient extends Mock implements GoTrueClient {}

// Мок для SupabaseService
class MockSupabaseService extends Mock {
  final client = MockSupabaseClient();
}

// Функция инициализации тестовой среды
void initTestEnvironment() {
  // Регистрируем мок для SharedPreferences
  SharedPreferences.setMockInitialValues({});
  
  // Создаем мок для Supabase
  registerFallbackValue(MockSupabaseClient());
}