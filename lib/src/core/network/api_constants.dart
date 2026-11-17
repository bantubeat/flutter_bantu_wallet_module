import '../config/my_app_env.dart';

final class ApiConstants {
  const ApiConstants._();

  static String get serverAddr => MyAppEnv.isProduction
      ? 'https://api-prod.bantubeat.com'
      : 'https://api.dev.bantubeat.com';
  static String get serverFeatAddr => MyAppEnv.isProduction
      ? 'https://api.feat-link.bantubeat.com'
      : 'https://api.feat-link.dev.bantubeat.com';

  static String get baseUrl => '$serverAddr/api';

  static String get featlinkBaseUrl => '$serverFeatAddr/api';

  static String get financeBaseUrl => MyAppEnv.isProduction
      ? 'https://pay.feat-link.com'
      : 'https://pay.dev.feat-link.com';

  static String get financeClientBaseUrl => '$financeBaseUrl/api/v1/client';

  static String get financeSessionTokenBaseUrl => '$serverFeatAddr/api';

  static const String financeSessionTokenPath = 'finance/session-token';
  static String get saloondprivedBg =>
      'packages/flutter_bantu_wallet_module/assets/images/saloondprivedBg.png';
  static String get servicesProBg =>
      'packages/flutter_bantu_wallet_module/assets/images/servicesProBg.png';
  static String get whatsaapImg =>
      'packages/flutter_bantu_wallet_module/assets/images/whatsaap.png';

  static String get websiteUrl => MyAppEnv.isProduction
      ? 'https://open.bantubeat.com'
      : 'https://test.dev.bantubeat.com';
}
