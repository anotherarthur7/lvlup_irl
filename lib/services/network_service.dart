// ============================================================================
// Файл: lib/services/network_service.dart
// Назначение: Проверка наличия интернет-соединения
// ============================================================================
import 'package:internet_connection_checker/internet_connection_checker.dart';

/// Сервис для проверки состояния интернет-соединения
/// Позволяет:
/// - Проверить наличие интернета в данный момент (hasInternet)
/// - Подписаться на изменения состояния сети (onInternetChange)
class NetworkService {
  final InternetConnectionChecker _checker = InternetConnectionChecker();

  Future<bool> get hasInternet async => await _checker.hasConnection;

  Stream<bool> get onInternetChange => _checker.onStatusChange.map(
    (status) => status == InternetConnectionStatus.connected,
  );
}