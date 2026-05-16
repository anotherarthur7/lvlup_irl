import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lvlup_irl/services/supabase_service.dart';

void main() {
  group('SupabaseService', () {
    setUpAll(() async {
      // Устанавливаем мок для SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      // Инициализируем Supabase только если не в CI режиме
      await SupabaseService().initialize();
    });

    test('service can be instantiated', () {
      expect(SupabaseService(), isNotNull);
    });
  });
}