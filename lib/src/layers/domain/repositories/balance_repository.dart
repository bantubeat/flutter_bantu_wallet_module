import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/enums/e_account_type.dart';

import '../entities/enums/e_withdrawal_eligibility.dart';
import '../entities/enums/e_withdrawal_response_status.dart';
import '../entities/payment_preference_entity.dart';
import '../entities/financial_transaction_entity.dart';
import '../entities/user_balance_entity.dart';
import '../entities/payout_method_entity.dart';
import '../entities/withdrawal_simulation_entity.dart';
import '../value_objects/requests/create_withdrawal_request.dart';
import '../value_objects/requests/payment_preference_input.dart';

abstract class BalanceRepository {
  Future<UserBalanceEntity> getUserBalance();

  Future<List<PaymentPreferenceEntity>> getPaymentPreferences();

  Future<PaymentPreferenceEntity> updatePaymentPreferences(
    PaymentPreferenceInput input,
  );

  Future<bool> checkPaymentPreferencesVerificationCode({
    required String uuid,
    required String code,
  });

  Future<void> resendPaymentPreferencesVerificationCode({
    required String uuid,
  });

  Future<bool> checkPaymentPreferencesEmailVerificationCode({
    required String uuid,
    required String code,
  });

  Future<void> resendPaymentPreferencesEmailVerificationCode({
    required String uuid,
  });

  Future<List<FinancialTransactionEntity>> getTransactions({
    required int limit,
    int page = 1,
    List<EFinancialTxStatus>? statusList,
    List<EFinancialTxType>? typesList,
    AccountType? accountType,
  });

  Future<EWithdrawalEligibility> checkWithdrawalEligibility();

  Future<EWithdrawalResponseStatus> requestWithdrawal(
    CreateWithdrawalRequest request,
  );

  Future<void> convertDiamonds({
    required String expectedValue,
    required String clientReference,
  });

  Future<PayoutMethodsResultEntity> getPayoutMethods({String? countryCode});

  Future<WithdrawalSimulationEntity> simulateWithdrawal({
    required num amount,
    required String paymentPreferenceUuid,
  });
}
