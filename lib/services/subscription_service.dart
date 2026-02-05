import 'package:shared_preferences/shared_preferences.dart';

/// Сервис для управления состоянием подписки
/// Использует SharedPreferences для сохранения данных между сессиями
class SubscriptionService {
  static const String _subscriptionKey = 'is_subscribed';
  static const String _subscriptionTypeKey = 'subscription_type';
  static const String _onboardingCompletedKey = 'onboarding_completed';

  static SubscriptionService? _instance;
  late SharedPreferences _prefs;

  SubscriptionService._();

  /// Получение singleton instance
  static Future<SubscriptionService> getInstance() async {
    if (_instance == null) {
      _instance = SubscriptionService._();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  /// Проверка наличия активной подписки
  bool get isSubscribed => _prefs.getBool(_subscriptionKey) ?? false;

  /// Получение типа подписки (monthly/yearly)
  String? get subscriptionType => _prefs.getString(_subscriptionTypeKey);

  /// Проверка завершения онбординга
  bool get isOnboardingCompleted =>
      _prefs.getBool(_onboardingCompletedKey) ?? false;

  /// Эмуляция покупки подписки
  Future<bool> purchaseSubscription(SubscriptionType type) async {
    // Эмулируем небольшую задержку как при реальной покупке
    await Future.delayed(const Duration(milliseconds: 500));

    // Сохраняем состояние подписки
    await _prefs.setBool(_subscriptionKey, true);
    await _prefs.setString(_subscriptionTypeKey, type.name);

    return true;
  }

  /// Отметка о завершении онбординга
  Future<void> completeOnboarding() async {
    await _prefs.setBool(_onboardingCompletedKey, true);
  }

  /// Сброс всех данных (для тестирования)
  Future<void> resetAll() async {
    await _prefs.remove(_subscriptionKey);
    await _prefs.remove(_subscriptionTypeKey);
    await _prefs.remove(_onboardingCompletedKey);
  }
}

/// Типы подписок
enum SubscriptionType {
  monthly,
  yearly,
}

extension SubscriptionTypeExtension on SubscriptionType {
  String get displayName {
    switch (this) {
      case SubscriptionType.monthly:
        return 'Месячная';
      case SubscriptionType.yearly:
        return 'Годовая';
    }
  }

  String get price {
    switch (this) {
      case SubscriptionType.monthly:
        return '299 ₽/мес';
      case SubscriptionType.yearly:
        return '1 990 ₽/год';
    }
  }

  String? get discount {
    switch (this) {
      case SubscriptionType.monthly:
        return null;
      case SubscriptionType.yearly:
        return 'Скидка 45%';
    }
  }
}
