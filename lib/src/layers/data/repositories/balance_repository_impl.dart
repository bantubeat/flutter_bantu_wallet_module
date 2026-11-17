import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrintStack;
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/enums/e_account_type.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/create_withdrawal_request.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/payment_preference_input.dart';

import '../../domain/entities/enums/e_withdrawal_eligibility.dart';
import '../../domain/entities/enums/e_withdrawal_response_status.dart';
import '../../domain/entities/exchange_bzc_pack_entity.dart';
import '../../domain/entities/payment_preference_entity.dart';
import '../../domain/entities/financial_transaction_entity.dart';
import '../../domain/entities/finance/finance_history_entity.dart';
import '../../domain/entities/user_balance_entity.dart';
import '../../domain/entities/payout_method_entity.dart';
import '../../domain/entities/payout_configs_entity.dart';
import '../../domain/entities/withdrawal_simulation_entity.dart';
import '../../domain/repositories/balance_repository.dart';
import '../../domain/repositories/finance_repository.dart';
import '../data_sources/bantubeat_api_data_source.dart';
import '../mappers/finance_balance_mapper.dart';
import '../mappers/finance_history_mapper.dart';

class BalanceRepositoryImpl implements BalanceRepository {
  final BantubeatApiDataSource _apiDataSource;
  final FinanceRepository? _financeRepository;
  final bool _financeEnabled;

  BalanceRepositoryImpl(
    this._apiDataSource, {
    FinanceRepository? financeRepository,
    bool financeEnabled = true,
  })  : _financeRepository = financeRepository,
        _financeEnabled = financeEnabled;

  @override
  Future<UserBalanceEntity> getUserBalance() async {
    final finance = _financeRepository;
    if (_financeEnabled && finance != null) {
      final balances = await finance.getBalances();
      return FinanceBalanceMapper.toUserBalance(balances);
    }

    try {
      final userModel = await _apiDataSource.get$balance();
      return userModel; // since UserBalanceModel extends UserBalance
    } catch (e, s) {
      debugPrintStack(label: e.toString(), stackTrace: s);
      rethrow;
    }
  }

  @override
  Future<EWithdrawalEligibility> checkWithdrawalEligibility() {
    return _apiDataSource.get$checkWithdrawalEligibilityStatus();
  }

  @override
  Future<String> generateWithdrawalPaymentSlip() {
    return _apiDataSource.get$publicGenerateWithdrawalPaymentSlip();
  }

  @override
  Future<EWithdrawalResponseStatus> requestWithdrawal(
    CreateWithdrawalRequest request,
  ) {
    return _apiDataSource.post$balanceWithdrawals(request);
  }

  @override
  Future<void> convertDiamonds(double diamondAmount) {
    return _apiDataSource.post$diamondConvert(diamondAmount);
  }

  @override
  Future<List<ExchangeBzcPackEntity>> getExchangeBzcPacks() {
    return _apiDataSource.get$publicExchangeBzcPacks();
  }

  @override
  Future<List<PaymentPreferenceEntity>> getPaymentPreferences() {
    return _apiDataSource.get$paymentPreferences();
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
    final finance = _financeRepository;
    if (_financeEnabled && finance != null) {
      final history = await finance.getHistory(
        page: page,
        perPage: limit,
        filters: FinanceHistoryFilters(
          accountType: _financeAccountType(accountType),
        ),
      );

      return FinanceHistoryMapper.toTransactions(history);
    }

    return _apiDataSource.get$transactions(
      limit: limit,
      page: page,
      statusList: statusList,
      typesList: typesList,
      accountType: accountType,
    );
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
  Future<PayoutMethodsResultEntity> getPayoutMethods() {
    return _apiDataSource.get$balancePayoutMethods();
  }

  @override
  Future<PayoutConfigsEntity> getPayoutConfigs() {
    return _apiDataSource.get$payoutConfigs();
  }

  @override
  Future<WithdrawalSimulationEntity> simulateWithdrawal({
    required num amount,
    required String paymentPreferenceUuid,
  }) {
    return _apiDataSource.post$balanceWithdrawalsSimulate(
      amount: amount,
      paymentPreferenceUuid: paymentPreferenceUuid,
    );
  }

  @override
  Future<void> resendPaymentPreferencesVerificationCode() {
    return _apiDataSource.post$paymentPreferencesResendCode();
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
