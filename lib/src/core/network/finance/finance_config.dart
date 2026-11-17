import '../api_constants.dart';

final class FinanceConfig {
  final String clientBaseUrl;
  final String sessionTokenBaseUrl;
  final String sessionTokenPath;
  final Duration requestTimeout;
  final Duration tokenRenewMargin;
  final Duration tokenDefaultLifetime;
  final int historyPerPageMax;

  const FinanceConfig({
    required this.clientBaseUrl,
    required this.sessionTokenBaseUrl,
    this.sessionTokenPath = ApiConstants.financeSessionTokenPath,
    this.requestTimeout = const Duration(seconds: 15),
    this.tokenRenewMargin = const Duration(minutes: 1),
    this.tokenDefaultLifetime = const Duration(minutes: 15),
    this.historyPerPageMax = 100,
  });

  factory FinanceConfig.defaults() {
    return FinanceConfig(
      clientBaseUrl: ApiConstants.financeClientBaseUrl,
      sessionTokenBaseUrl: ApiConstants.financeSessionTokenBaseUrl,
    );
  }
}
