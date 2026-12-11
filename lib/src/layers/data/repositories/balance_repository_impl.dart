import 'package:dio/dio.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/enums/e_account_type.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/create_withdrawal_request.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/payment_preference_input.dart';

import '../../domain/entities/enums/e_withdrawal_eligibility.dart';
import '../../domain/entities/enums/e_withdrawal_response_status.dart';
import '../../domain/entities/payment_preference_entity.dart';
import '../../domain/entities/financial_transaction_entity.dart';
import '../../domain/entities/finance/finance_history_entity.dart';
import '../../domain/entities/user_balance_entity.dart';
import '../../domain/entities/payout_method_entity.dart';
import '../../domain/entities/withdrawal_simulation_entity.dart';
import '../../domain/repositories/balance_repository.dart';
import '../../domain/repositories/finance_repository.dart';
import '../data_sources/bantubeat_api_data_source.dart';
import '../models/payment_preference_model.dart';
import '../mappers/finance_balance_mapper.dart';
import '../mappers/finance_history_mapper.dart';

class BalanceRepositoryImpl implements BalanceRepository {
  final BantubeatApiDataSource _apiDataSource;
  final FinanceRepository _financeRepository;

  BalanceRepositoryImpl(
    this._apiDataSource, {
    required FinanceRepository financeRepository,
  }) : _financeRepository = financeRepository;

  @override
  Future<UserBalanceEntity> getUserBalance() async {
    final balances = await _financeRepository.getBalances();
    return FinanceBalanceMapper.toUserBalance(balances);
  }

  @override
  Future<EWithdrawalEligibility> checkWithdrawalEligibility() {
    return _apiDataSource.get$checkWithdrawalEligibilityStatus();
  }

  @override
  @override
  Future<EWithdrawalResponseStatus> requestWithdrawal(
    CreateWithdrawalRequest request,
  ) {
    return _apiDataSource.post$financeWithdrawals(request);
  }

  @override
  Future<void> convertDiamonds({
    required String expectedValue,
    required String clientReference,
  }) {
    return _apiDataSource.post$financeDiamondConvert(
      expectedValue: expectedValue,
      clientReference: clientReference,
    );
  }

  @override
  Future<List<PaymentPreferenceEntity>> getPaymentPreferences() async {
    final accounts = await _apiDataSource.get$financePayoutAccounts();
    final preferences = await _apiDataSource.get$financePayoutPreferences();
    final seen = <String>{};
    return [
      ...accounts.map(PaymentPreferenceModel.fromPayoutJson),
      ...preferences.map(PaymentPreferenceModel.fromPayoutPreferenceJson),
    ].where((item) => seen.add(item.uuid)).toList();
  }

  @override
  Future<PaymentPreferenceEntity> updatePaymentPreferences(
    PaymentPreferenceInput input,
  ) {
    return _apiDataSource.post$paymentPreferences(input);
  }

  @override
  Future<bool> checkPaymentPreferencesVerificationCode({
    required String uuid,
    required String code,
  }) {
    return _apiDataSource
        .post$paymentPreferencesVerifyOtp(uuid: uuid, code: code)
        .then((_) => true)
        .catchError((err) {
      if (err is DioException) {
        final status = err.response?.statusCode ?? 0;
        if (400 <= status && status <= 499) return false;
      }

      throw err;
    });
  }

  @override
  Future<List<FinancialTransactionEntity>> getTransactions({
    required int limit,
    int page = 1,
    List<EFinancialTxStatus>? statusList,
    List<EFinancialTxType>? typesList,
    AccountType? accountType,
  }) async {
    final history = await _financeRepository.getHistory(
      page: page,
      perPage: limit,
      filters: FinanceHistoryFilters(
        accountType: _financeAccountType(accountType),
      ),
    );

    return FinanceHistoryMapper.toTransactions(history);
  }

  String? _financeAccountType(AccountType? accountType) {
    switch (accountType) {
      case AccountType.payment:
        return 'payment';
      case AccountType.revenue:
        return 'revenue_money';
      case AccountType.bzc:
        return 'bzc';
      case null:
        return null;
    }
  }

  @override
  Future<PayoutMethodsResultEntity> getPayoutMethods({String? countryCode}) {
    return _apiDataSource.get$financePayoutOptions(countryCode: countryCode);
  }

  @override
  Future<WithdrawalSimulationEntity> simulateWithdrawal({
    required num amount,
    required String paymentPreferenceUuid,
  }) {
    return _apiDataSource.get$financeWithdrawalsQuote(
      amount: amount,
      payoutAccount: paymentPreferenceUuid,
    );
  }

  @override
  Future<void> resendPaymentPreferencesVerificationCode({
    required String uuid,
  }) {
    return _apiDataSource.post$paymentPreferencesResendCode(uuid: uuid);
  }

  @override
  Future<bool> checkPaymentPreferencesEmailVerificationCode({
    required String uuid,
    required String code,
  }) {
    return _apiDataSource
        .post$paymentPreferencesVerifyEmailCode(uuid: uuid, code: code)
        .then((_) => true)
        .catchError((err) {
      if (err is DioException) {
        final status = err.response?.statusCode ?? 0;
        if (400 <= status && status <= 499) return false;
      }

      throw err;
    });
  }

  @override
  Future<void> resendPaymentPreferencesEmailVerificationCode({
    required String uuid,
  }) {
    return _apiDataSource.post$paymentPreferencesResendEmailCode(uuid: uuid);
  }
}
