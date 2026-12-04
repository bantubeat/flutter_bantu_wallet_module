import 'dart:math';

import '../../core/network/finance/finance_error.dart';
import '../domain/entities/finance/finance_deposit_entity.dart';
import '../domain/use_cases/finance/get_finance_deposit_use_case.dart';

class PaymentReturnHandler {
  static const _pollDelays = [2, 3, 5, 8, 13, 20, 30];
  static const _pollLimit = Duration(minutes: 5);

  final GetFinanceDepositUseCase _getDeposit;
  final Future<void> Function() _refreshBalance;

  PaymentReturnHandler({
    required GetFinanceDepositUseCase getDeposit,
    required Future<void> Function() refreshBalance,
  })  : _getDeposit = getDeposit,
        _refreshBalance = refreshBalance;

  static bool isPaymentReturn(Uri uri) => uuidFrom(uri) != null;

  static String? uuidFrom(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host != 'pay.dev.feat-link.com' && host != 'pay.feat-link.com') {
      return null;
    }

    final segments =
        uri.pathSegments.where((segment) => segment.isNotEmpty).toList();

    final featlinkIndex = segments.indexOf('featlink');
    if (featlinkIndex >= 0 && segments.length > featlinkIndex + 1) {
      return Uri.decodeComponent(segments[featlinkIndex + 1]);
    }

    final completedIndex = segments.indexOf('completed');
    if (completedIndex >= 0 && segments.length > completedIndex + 1) {
      return Uri.decodeComponent(segments[completedIndex + 1]);
    }

    return null;
  }

  Future<FinanceDepositEntity?> resolve(String uuid) async {
    await _safeRefreshBalance();

    final startedAt = DateTime.now();
    var checks = 0;

    while (true) {
      try {
        final deposit = await _getDeposit.call(GetFinanceDepositParams(uuid: uuid));
        if (deposit.status == 'succeeded' || deposit.status == 'failed') {
          await _safeRefreshBalance();
          return deposit;
        }
      } on FinanceError catch (error) {
        if (error.code == 'deposit_not_found' ||
            error.code.startsWith('FINANCE_')) {
          return null;
        }
      } catch (_) {}

      final left = _pollLimit - DateTime.now().difference(startedAt);
      if (left <= Duration.zero) return null;

      final seconds = _pollDelays[min(checks, _pollDelays.length - 1)];
      final wait = Duration(seconds: seconds);
      checks++;

      await Future<void>.delayed(wait < left ? wait : left);
    }
  }

  Future<void> _safeRefreshBalance() async {
    try {
      await _refreshBalance();
    } catch (_) {}
  }
}
