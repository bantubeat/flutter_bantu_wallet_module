import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../../../core/generated/locale_keys.g.dart';
import '../../../../../../core/network/finance/finance_error.dart';
import '../../../../../domain/entities/enums/e_payment_method.dart';
import '../../../../../domain/entities/finance/finance_deposit_entity.dart';
import '../../../../../domain/entities/user_entity.dart';
import '../../../../../domain/use_cases/finance/create_finance_deposit_use_case.dart';
import '../../../../../domain/use_cases/finance/get_finance_deposit_use_case.dart';
import '../../../../cubits/user_balance_cubit.dart';
import '../../../../helpers/ui_alert_helpers.dart';
import '../../../../localization/string_translate_extension.dart';
import '../../../../navigation/wallet_routes.dart';
import '../../../../widgets/payment_web_view.dart';

mixin PayWithBantubeat {
  static const _networkRetries = 2;
  static const _depositDelays = [2, 3, 5, 8, 13, 20, 30];
  static const _depositLimit = Duration(minutes: 5);

  Future<void> payWithBantubeat(
    BuildContext context,
    EPaymentMethod paymentMethod,
    double amount, [
    String? currency,
    UserEntity? user,
  ]) async {
    final key = _newIdempotencyKey();
    FinanceDepositCreatedEntity? created;

    for (var attempt = 0; created == null; attempt++) {
      try {
        created = await Modular.get<CreateFinanceDepositUseCase>().call(
          CreateFinanceDepositParams(
            request: FinanceDepositRequest(
              method: _financeMethod(paymentMethod),
              amount: _formatAmount(amount),
              email: user?.email,
              phoneNumber: user?.telephone,
              name: _customerName(user),
            ),
            idempotencyKey: key,
            returnTo: 'web',
          ),
        );
      } on FinanceError catch (error) {
        if (error.code != 'network' || attempt >= _networkRetries) {
          UiAlertHelpers.showErrorToast(error.message ?? error.toString());
          return;
        }
      } catch (error) {
        UiAlertHelpers.showErrorToast(error.toString());
        return;
      }
    }

    final paymentUrl = created.paymentUrl;
    if (paymentUrl == null || paymentUrl.isEmpty) {
      UiAlertHelpers.showErrorToast('Payment link unavailable');
      return;
    }

    if (!context.mounted) return;

    final finished = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PaymentWebView(
          paymentUrl: paymentUrl,
          depositUuid: created!.deposit.uuid,
        ),
      ),
    );

    await _refreshBalance();

    final uuid = created.deposit.uuid;
    if (uuid == null || uuid.isEmpty) return;

    final deposit = await _waitForFinalDeposit(
      uuid,
      limit: finished == true ? _depositLimit : const Duration(seconds: 30),
    );

    await _refreshBalance();

    if (deposit?.status == 'succeeded') {
      UiAlertHelpers.showSuccessToast(
        LocaleKeys.wallet_module_deposit_page_payment_done_check_account.tr(),
      );
      if (context.mounted) {
        Modular.get<WalletRoutes>().transactions.push();
      }
    } else if (deposit?.status == 'failed') {
      UiAlertHelpers.showErrorToast(
        LocaleKeys.wallet_module_common_an_error_occur.tr(),
      );
    } else if (finished == true && context.mounted) {
      UiAlertHelpers.showInfoSnackBar(
        context,
        LocaleKeys.wallet_module_deposit_page_payment_done_check_account.tr(),
      );
    }
  }

  Future<FinanceDepositEntity?> _waitForFinalDeposit(
    String uuid, {
    required Duration limit,
  }) async {
    final startedAt = DateTime.now();
    var checks = 0;

    while (true) {
      try {
        final deposit = await Modular.get<GetFinanceDepositUseCase>().call(
          GetFinanceDepositParams(uuid: uuid),
        );

        if (deposit.status == 'succeeded' || deposit.status == 'failed') {
          return deposit;
        }
      } on FinanceError catch (error) {
        if (error.code == 'deposit_not_found' ||
            error.code.startsWith('FINANCE_')) {
          return null;
        }
      } catch (_) {
        // Retried at the next interval.
      }

      final left = limit - DateTime.now().difference(startedAt);
      if (left <= Duration.zero) return null;

      final seconds = _depositDelays[min(checks, _depositDelays.length - 1)];
      final wait = Duration(seconds: seconds);
      checks++;

      await Future<void>.delayed(wait < left ? wait : left);
    }
  }

  Future<void> _refreshBalance() async {
    try {
      await Modular.get<UserBalanceCubit>().fetchUserBalance();
    } catch (_) {
      // The next screen read will refresh it again.
    }
  }

  String _financeMethod(EPaymentMethod method) {
    switch (method) {
      case EPaymentMethod.flutterwave:
        return 'flutterwave';
      case EPaymentMethod.stripe:
        return 'card';
      case EPaymentMethod.paypal:
        return 'paypal';
    }
  }

  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) return amount.toStringAsFixed(0);

    return amount.toString();
  }

  String? _customerName(UserEntity? user) {
    if (user == null) return null;

    final name = user.noms.trim();
    if (name.isNotEmpty) return name;

    final parts = [user.prenom, user.nom]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    return parts.isEmpty ? null : parts.join(' ');
  }

  String _newIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}
