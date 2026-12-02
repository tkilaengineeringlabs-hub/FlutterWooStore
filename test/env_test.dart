import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/core/config/app_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('bundled environment uses offline demo and fictional credentials',
      () async {
    await AppConfig.initialize();
    expect(AppConfig.validateEnvironment, returnsNormally);
    expect(AppConfig.demoMode, isTrue);
    expect(AppConfig.baseUrl, 'https://demo.invalid');
    expect(AppConfig.consumerKey, contains('not_a_real'));
    expect(AppConfig.consumerSecret, contains('not_a_real'));
    expect(AppConfig.enableAnalytics, isFalse);
    expect(AppConfig.enableCrashReporting, isFalse);
    expect(AppConfig.enablePushNotifications, isFalse);
    expect(AppConfig.payHereIsSandbox, isTrue);
  });
}
