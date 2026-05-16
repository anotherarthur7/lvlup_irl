# LVLUP-IRL

LVLUP-IRL — мобильное приложение для трекинга времени саморазвития.

## Особенности

- 📱 Offline-first: все данные хранятся локально (Hive)
- ☁️ Синхронизация с облаком (Supabase) при наличии интернета
- 🎯 Чистая архитектура (Clean Architecture + BLoC)
- ✅ Модульные и виджетные тесты
- 📊 Покрытие тестами >20%

## Технологии

- Flutter 3.24+
- Hive (локальное хранилище)
- Supabase (бэкенд + аутентификация)
- BLoC (управление состоянием)
- get_it (DI)

## Запуск

### Требования

- Flutter SDK 3.24+
- Android Studio / VS Code
- Android эмулятор или физическое устройство

### Установка

```bash
git clone https://github.com/your-username/lvlup-irl.git
cd lvlup-irl
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run