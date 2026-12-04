import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:pay/pay.dart';

import '../../../../../../core/config/payment_configurations.dart';
import '../../../../../domain/entities/enums/e_payment_method.dart';
import '../../../../../domain/entities/user_entity.dart';
import '../../../../../presentation/helpers/ui_alert_helpers.dart';

mixin PayWithGoogle {
  BuildContext get context;

  Future<void> payWithBantubeat(
    BuildContext context,
    EPaymentMethod paymentMethod,
    double amount, {
    String? currency,
    UserEntity? user,
    String? googlePayToken,
    String? applePayToken,
  });

  PaymentConfiguration getGooglePaymentConfiguration({
    required String countryIso2,
    required String currency,
  }) {
    return PaymentConfiguration.fromJsonString(
      defaultGooglePay
          .replaceAll('"countryCode": "US"', '"countryCode": "$countryIso2"')
          .replaceAll('"currencyCode": "USD"', '"currencyCode": "$currency"'),
    );
  }

  Future<void> payWithGoogle({
    required double amount,
    required String countryIso2,
    required String currency,
    UserEntity? user,
  }) async {
    final payClient = Pay({
      PayProvider.google_pay: getGooglePaymentConfiguration(
        countryIso2: countryIso2,
        currency: currency,
      ),
    });

    Map<String, dynamic>? result;
    try {
      result = await payClient.showPaymentSelector(
        PayProvider.google_pay,
        [
          PaymentItem(
            label: 'Total',
            amount: amount.toStringAsFixed(2),
            type: PaymentItemType.total,
            status: PaymentItemStatus.final_price,
          ),
        ],
      );
    } on PlatformException catch (e) {
      UiAlertHelpers.showErrorToast('${e.code}: ${e.message}');
      return;
    }

    await onGooglePayResult(
      result,
      amount: amount,
      currency: currency,
      user: user,
    );
  }

  Future<void> onGooglePayResult(
    Map<String, dynamic>? result, {
    required double amount,
    required String currency,
    UserEntity? user,
  }) async {
    if (result == null) return;

    final paymentMethodData = result['paymentMethodData'];
    if (paymentMethodData is! Map) return;

    final tokenizationData = paymentMethodData['tokenizationData'];
    if (tokenizationData is! Map) return;

    final rawToken = tokenizationData['token'];
    if (rawToken == null) return;

    final googlePayToken = rawToken.toString();
    if (googlePayToken.isEmpty || googlePayToken.length > 512) {
      UiAlertHelpers.showErrorToast('Invalid Google Pay token');
      return;
    }

    await payWithBantubeat(
      context,
      EPaymentMethod.googlePay,
      amount,
      currency: currency,
      user: user,
      googlePayToken: googlePayToken,
    );
  }
}
