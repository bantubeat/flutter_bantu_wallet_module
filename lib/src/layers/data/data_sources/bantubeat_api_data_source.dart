import 'package:dio/dio.dart' show FormData, MultipartFile;
import 'package:flutter_bantu_wallet_module/src/layers/data/models/eligible_country.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/enums/e_account_type.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/enums/e_kyc_status.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/enums/e_withdrawal_response_status.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/profile_completion_entity.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/create_withdrawal_request.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/payment_preference_input.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/value_objects/requests/personal_infos_input.dart';

import '../../../core/network/my_http/my_http.dart';
import '../../domain/entities/enums/e_withdrawal_eligibility.dart';
import '../models/bzc_purchase_quote_model.dart';
import '../models/currency_item_model.dart';
import '../models/currency_rates_model.dart';
import '../models/diamond_convert_rate_model.dart';
import '../models/payment_preference_model.dart';
import '../models/payout_method_model.dart';
import '../models/exchange_transaction_model.dart';
import '../models/withdrawal_simulation_model.dart';
import '../models/kyc_session_model.dart';
import '../models/token_price_model.dart';
import '../models/user_model.dart';

///
/// This is a Bantubeat API Data Source, all methods are named regarding to the
/// api path to call, first is the HTTP METHOD to use GET, POST, etc
/// then the second is the uri in cameCase, so GET /public/all-currencies will
/// be  get$publicAllCurrencies.
const _supportedCurrencyCodes = <String, String>{
  'EUR': 'Euro',
  'USD': 'Dollar américain',
  'XAF': 'Franc CFA (CEMAC)',
  'XOF': 'Franc CFA (UEMOA)',
  'NGN': 'Naira nigérian',
  'GHS': 'Cedi ghanéen',
  'KES': 'Shilling kényan',
  'UGX': 'Shilling ougandais',
  'RWF': 'Franc rwandais',
  'TZS': 'Shilling tanzanien',
  'MAD': 'Dirham marocain',
  'DZD': 'Dinar algérien',
  'TND': 'Dinar tunisien',
  'EGP': 'Livre égyptienne',
  'ZAR': 'Rand sud-africain',
  'CDF': 'Franc congolais',
  'GNF': 'Franc guinéen',
};

final class BantubeatApiDataSource {
  final WalletHttpClient _client;
  final WalletHttpClient _cachedClient;
  final WalletHttpClient _authClient;

  const BantubeatApiDataSource({
    required WalletHttpClient client,
    required WalletHttpClient cachedClient,
    WalletHttpClient? authClient,
  })  : _client = client,
        _cachedClient = cachedClient,
        _authClient = authClient ?? client;

  Future<UserModel> get$authUser() {
    return _authClient
        .get('/auth/user')
        .then((r) => UserModel.fromJson(r.data));
  }

  /// Check if the current user's profile is complete.
  Future<ProfileCompletionEntity> get$accountProfileCompletion() {
    return _authClient
        .get('/account/profile-completion')
        .then((r) => ProfileCompletionEntity.fromJson(r.data));
  }

  /// Save the current user's personal informations.
  Future<void> patch$accountPersonalInfos(PersonalInfosInput input) {
    return _authClient
        .patch('/account/personal-infos', body: input.toJson())
        .then((r) => {});
  }

  Future<List<CurrencyItemModel>> get$publicAllCurrencies() async {
    return _supportedCurrencyCodes.entries
        .map(
          (e) => CurrencyItemModel(
            code: e.key,
            oneEurValue: 1,
            description: e.value,
          ),
        )
        .toList();
  }

  /// Get currencies rates
  Future<CurrencyRatesModel> get$publicCurrencies() {
    return _cachedClient
        .get('/public/currencies')
        .then((r) => CurrencyRatesModel.fromJson(r.data));
  }

  Future<List<EligibleCountry>?> get$checkMonetizationEligibleCountries([
    String? countryCode,
  ]) async {
    final code = countryCode?.trim();
    if (code == null || code.isEmpty) return null;

    try {
      final response = await _authClient.get(
        '/pro-profile/monetization/check-country'
        '?country_code=${Uri.encodeComponent(code.toUpperCase())}',
      );
      final data = response.data;
      final config = _extractCountryConfig(data);
      if (config == null) return null;
      return [EligibleCountry.fromJson(config)];
    } on MyHttpClientSideException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Country codes enabled for a monetisation tool (e.g. `gift`).
  Future<List<String>> get$financeMonetisationCountries(String tool) async {
    final data = await _authClient.get(
      '/finance/monetisation/countries'
      '?tool=${Uri.encodeComponent(tool)}',
    ).then((r) => r.data);
    final countries = data is Map ? data['countries'] : null;
    if (countries is! List) return [];
    return countries.whereType<String>().toList();
  }

  Map<String, dynamic>? _extractCountryConfig(dynamic data) {
    if (data is! Map) return null;

    final map = data.cast<String, dynamic>();
    for (final key in const ['data', 'country', 'config']) {
      final nested = map[key];
      if (nested is Map) return nested.cast<String, dynamic>();
    }
    return map;
  }

  /// Check if user can make a withdrawal from the finance KYC conditions.
  Future<EWithdrawalEligibility> get$checkWithdrawalEligibilityStatus() async {
    try {
      final response = await _authClient.get('/finance/users/kyc');
      final data = response.data;
      final kyc = data is Map ? data['kyc'] : null;
      final withdrawals = kyc is Map
          ? kyc['withdrawals']
          : data is Map
              ? data['withdrawals']
              : null;

      if (withdrawals is! Map) return EWithdrawalEligibility.eligible;
      if (withdrawals['allowed'] == true) {
        return EWithdrawalEligibility.eligible;
      }

      final reason = withdrawals['reason']?.toString().toLowerCase();
      switch (reason) {
        case 'kyc_required':
          return EWithdrawalEligibility.kycNotValidated;
        case 'too_early':
        case 'withdrawal_locked':
          return EWithdrawalEligibility.invalidRequestPeriod;
        case 'pending_withdrawal':
        case 'too_frequent':
          return EWithdrawalEligibility.pendingWithdrawal;
        case 'already_made_withdrawal':
          return EWithdrawalEligibility.alreadyMadeWithdrawal;
        default:
          return EWithdrawalEligibility.unknownError;
      }
    } on MyHttpClientSideException catch (err) {
      final statusCode = err.statusCode;
      return EWithdrawalEligibility.values.firstWhere(
        (item) => item.httpCode == statusCode,
        orElse: () => EWithdrawalEligibility.unknownError,
      );
    } catch (_) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> get$financePayoutPreferences() async {
    final data = await _authClient
        .get('/finance/payout-preferences')
        .then((r) => r.data);
    final items = data is Map<String, dynamic> ? data['items'] : data;
    if (items is! List) return [];
    return items.whereType<Map<String, dynamic>>().toList();
  }

  Future<PaymentPreferenceModel> post$paymentPreferences(
    PaymentPreferenceInput input,
  ) {
    final body = input.toJson();
    return _authClient.post(
      '/finance/payout-preferences',
      body: {
        'method': input.accountType == EAccountType.bankTransfer
            ? 'bank'
            : 'mobile_money',
        'detail_country': body['detail_country'] ?? '',
        'first_name': body['first_name'] ?? '',
        'last_name': body['last_name'] ?? '',
        'birth_date': body['birth_date'] ?? '',
        'city': body['city'] ?? '',
        'postal_code': body['postal_code'] ?? '',
        for (final key in const [
          'detail_operator',
          'detail_phone',
          'detail_iban',
          'detail_bank_name',
          'detail_bic',
          'street',
        ])
          if (body[key] != null) key: body[key],
      },
    ).then((r) => PaymentPreferenceModel.fromPayoutPreferenceJson(r.data));
  }

  Future<void> post$paymentPreferencesVerifyOtp({
    required String uuid,
    required String code,
  }) {
    return _authClient.post(
      '/finance/payout-preferences/$uuid/verify-phone-otp',
      body: {'code': code},
    ).then((r) => {});
  }


  Future<void> post$paymentPreferencesResendCode({required String uuid}) {
    return _authClient
        .post('/finance/payout-preferences/$uuid/resend-phone-otp')
        .then((r) => {});
  }

  Future<void> post$paymentPreferencesVerifyEmailCode({
    required String uuid,
    required String code,
  }) {
    return _authClient.post(
      '/finance/payout-preferences/$uuid/verify-email-otp',
      body: {'code': code},
    ).then((r) => {});
  }


  Future<void> post$paymentPreferencesResendEmailCode({
    required String uuid,
  }) {
    return _authClient
        .post('/finance/payout-preferences/$uuid/resend-email-otp')
        .then((r) => {});
  }

  /// Get token packs for the given country.
  Future<TokenPriceModel> get$publicTokenPrices(String countryCode) {
    final code = countryCode.trim().toUpperCase();
    return _authClient
        .get('/public/token-prices/${Uri.encodeComponent(code)}')
        .then((r) => TokenPriceModel.fromJson(r.data));
  }

  /// Get the diamond conversion quote for the current user's full balance.
  Future<DiamondConvertRateModel> get$diamondConvertRate() {
    return _authClient
        .get('/finance/diamonds/conversion-quote')
        .then((r) => DiamondConvertRateModel.fromFinanceQuote(r.data));
  }

  /// Convert all available diamonds using the accepted quote value.
  Future<void> post$financeDiamondConvert({
    required String expectedValue,
    required String clientReference,
  }) {
    return _authClient.post(
      '/finance/diamonds/convert',
      body: {
        'expected_value': expectedValue,
        'client_reference': clientReference,
      },
    ).then((r) {});
  }

  /// Quote a BZC purchase.
  Future<BzcPurchaseQuoteModel> get$financeBzcQuote(int quantity) {
    return _authClient
        .get('/finance/bzc/quote?quantity=$quantity')
        .then((r) => BzcPurchaseQuoteModel.fromJson(r.data));
  }

  /// Purchase BZC with an accepted quote.
  Future<ExchangeTransactionModel> post$financeBzcPurchase({
    required int quantity,
    required String expectedTotalTtc,
    required String clientReference,
  }) {
    return _authClient.post(
      '/finance/bzc/purchase',
      body: {
        'quantity': quantity,
        'expected_total_ttc': expectedTotalTtc,
        'client_reference': clientReference,
      },
      headers: {'Idempotency-Key': clientReference},
    ).then(
      (r) => ExchangeTransactionModel.fromFinanceBzcPurchase(r.data),
    );
  }

  Future<PayoutMethodsResultModel> get$financePayoutOptions({
    String? countryCode,
  }) async {
    final code = countryCode?.trim();
    final query = (code != null && code.isNotEmpty)
        ? '?country=${Uri.encodeComponent(code.toUpperCase())}'
        : '';
    final data = await _authClient
        .get('/finance/payout-options$query')
        .then((r) => r.data);
    final json = data is Map
        ? (data['options'] is Map ? data['options'] : data)
        : <String, dynamic>{};
    return PayoutMethodsResultModel.fromJson(Map<String, dynamic>.from(json));
  }

  Future<EKycStatus> get$accountKyc() async {
    try {
      final response = await _authClient.get('/finance/users/kyc');
      final data = response.data;
      final kyc = data is Map ? data['kyc'] : null;
      final status = kyc is Map
          ? kyc['status']
          : data is Map
              ? data['status']
              : null;
      if (status == null || status is! String) return EKycStatus.unknow;
      switch (status.toUpperCase()) {
        case 'PENDING':
        case 'IN_REVIEW':
          return EKycStatus.pending;
        case 'SUCCESS':
        case 'APPROVED':
          return EKycStatus.success;
        case 'FAILED':
        case 'DECLINED':
        case 'EXPIRED':
          return EKycStatus.failed;
        case 'NONE':
          return EKycStatus.notSubmitted;
        default:
          return EKycStatus.unknow;
      }
    } catch (err) {
      if (err is MyHttpClientSideException && err.statusCode == 404) {
        return EKycStatus.notSubmitted;
      }
      rethrow;
    }
  }

  Future<void> post$financeWithdrawalsSendOtp() {
    return _authClient
        .post('/finance/withdrawals/send-otp')
        .then((r) => {});
  }

  Future<KycSessionModel> post$accountKycSession({required bool isCompany}) {
    final reference = 'kyc-${isCompany ? 'company' : 'personal'}-'
        '${DateTime.now().microsecondsSinceEpoch}';
    return _authClient.post(
      '/finance/users/kyc/session',
      body: {'client_reference': reference},
    ).then((r) => KycSessionModel.fromJson(r.data));
  }

  /// Upload a file as multipart/form-data. The [context] value determines the
  /// server storage folder (e.g. 'monetization_document').
  /// Returns the public URL of the uploaded file.
  Future<String> post$accountUpload({
    required String filePath,
    required String fileName,
    required String context,
  }) async {
    final multipartFile = await MultipartFile.fromFile(
      filePath,
      filename: fileName,
    );
    final formData = FormData.fromMap({
      'context': context,
      'file': multipartFile,
    });
    final data = await _client
        .post('/account/upload', body: formData)
        .then((r) => r.data);
    if (data is String && data.isNotEmpty) return data;
    if (data is Map) {
      final nested = data['data'];
      final dynamic url = data['url'] ??
          data['document_url'] ??
          data['path'] ??
          (nested is Map
              ? nested['url'] ?? nested['document_url'] ?? nested['path']
              : null);
      if (url is String && url.isNotEmpty) return url;
    }
    throw const MyHttpBadRequestException(
      message: 'The upload response does not contain a file URL',
    );
  }

  /// Create or update the tax identity for the given [accountType].
  Future<void> post$financeTaxIdentities({
    required String accountType,
    required String fiscalIdNumber,
    required String documentUrl,
  }) {
    return _authClient.post(
      '/finance/tax-identities',
      body: {
        'account_type': accountType,
        'fiscal_id_number': fiscalIdNumber,
        'document_url': documentUrl,
      },
    ).then((r) => {});
  }

  Future<List<Map<String, dynamic>>> get$financeTaxIdentities() async {
    final data = await _authClient
        .get('/finance/tax-identities')
        .then((r) => r.data);
    final List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is Map) {
      final items = data['items'] ?? data['data'];
      list = items is List ? items : const [];
    } else {
      list = const [];
    }
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> delete$financeTaxIdentity(String uuid) {
    return _authClient
        .delete('/finance/tax-identities/$uuid')
        .then((r) => {});
  }

  /// Get the current user's payout accounts. Returns an empty list when none
  /// exists.
  Future<List<Map<String, dynamic>>> get$financePayoutAccounts() async {
    try {
      final data = await _authClient
          .get('/finance/payout-accounts')
          .then((r) => r.data);
      final accounts = data is Map<String, dynamic>
          ? data['payout_accounts']
          : data;
      if (accounts is! List) return [];
      return accounts.whereType<Map<String, dynamic>>().toList();
    } on MyHttpNotFoundException {
      return [];
    }
  }

  Future<EWithdrawalResponseStatus> post$financeWithdrawals(
    CreateWithdrawalRequest request,
  ) {
    final clientReference = request.clientReference ??
        'wd-${DateTime.now().microsecondsSinceEpoch}';
    return _authClient.post(
      '/finance/withdrawals',
      headers: {'Idempotency-Key': clientReference},
      body: {
        'payout_account': request.paymentPreference.uuid,
        'amount': request.amount.toString(),
        'expected_net': (request.expectedNet ?? request.amount).toString(),
        'certified': true,
        'client_reference': clientReference,
        'otp_code': request.otpCode,
      },
    ).then((r) => EWithdrawalResponseStatus.successfullyCreated).catchError(
      (err) {
        if (err is MyHttpClientSideException) {
          return EWithdrawalResponseStatus.fromHttpCode(err.statusCode);
        }
        throw err;
      },
    );
  }

  Future<WithdrawalSimulationModel> get$financeWithdrawalsQuote({
    required num amount,
    required String payoutAccount,
  }) {
    return _authClient
        .get(
          '/finance/withdrawals/quote'
          '?payout_account=${Uri.encodeComponent(payoutAccount)}'
          '&amount=${Uri.encodeComponent(amount.toString())}',
        )
        .then(
          (r) => WithdrawalSimulationModel.fromFinanceQuote(
            r.data,
            amount: amount,
            payoutAccount: payoutAccount,
          ),
        );
  }
}
