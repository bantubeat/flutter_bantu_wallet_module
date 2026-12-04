import 'package:flutter_bantu_wallet_module/flutter_bantu_wallet_module.dart';
import 'package:flutter_bantu_wallet_module/src/core/network/my_http/my_http.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_balances_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_deposit_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_history_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_revenue_model.dart';

class FinanceApiDataSource {
  final WalletHttpClient _client;
  final WalletHttpClient _appClient;
  final FinanceConfig _config;

  const FinanceApiDataSource({
    required WalletHttpClient client,
    required WalletHttpClient appClient,
    required FinanceConfig config,
  })  : _client = client,
        _appClient = appClient,
        _config = config;

  Future<FinanceBalancesEntity> getBalances() {
    return _run(() async {
      final response = await _client.get<FinanceBalancesModel>(
        '/balances',
        parseJson: FinanceBalancesModel.fromJson,
      );

      return response.data;
    });
  }

  Future<FinanceHistoryPageEntity> getHistory({
    int page = 1,
    int? perPage,
    FinanceHistoryFilters filters = const FinanceHistoryFilters(),
  }) {
    return _run(() async {
      final response = await _client.get<FinanceHistoryPageModel>(
        _withQuery('/history', {
          'page': '${page < 1 ? 1 : page}',
          'per_page': '${_clampPerPage(perPage)}',
          'account_type': filters.accountType,
          'type': filters.type,
          'from': filters.from,
          'to': filters.to,
        }),
        parseJson: FinanceHistoryPageModel.fromJson,
      );

      return response.data;
    });
  }

  Future<FinanceRevenueSummaryEntity> getRevenueSummary({required int year}) {
    return _run(() async {
      final response = await _client.get<FinanceRevenueSummaryModel>(
        _withQuery('/revenue-summary', {'year': '$year'}),
        parseJson: FinanceRevenueSummaryModel.fromJson,
      );

      return response.data;
    });
  }

  Future<FinanceDepositsPageEntity> getDeposits({
    int page = 1,
    int? perPage,
  }) {
    return _run(() async {
      final response = await _client.get<FinanceDepositsPageModel>(
        _withQuery('/deposits', {
          'page': '${page < 1 ? 1 : page}',
          'per_page': '${_clampPerPage(perPage)}',
        }),
        parseJson: FinanceDepositsPageModel.fromJson,
      );

      return response.data;
    });
  }

  Future<FinanceDepositEstimateEntity> estimateDeposit({
    required String method,
    required String amount,
  }) {
    return _run(() async {
      final response = await _client.get<FinanceDepositEstimateModel>(
        _withQuery('/deposits/estimate', {
          'method': method,
          'amount': amount,
        }),
        parseJson: FinanceDepositEstimateModel.fromJson,
      );

      return response.data;
    });
  }

  Future<FinanceDepositEntity> getDeposit(String uuid) {
    return _run(() async {
      final response = await _client.get<FinanceDepositModel>(
        '/deposits/${Uri.encodeComponent(uuid)}',
        parseJson: FinanceDepositModel.fromJson,
      );

      return response.data;
    });
  }

  Future<FinanceDepositCreatedEntity> createDeposit(
    FinanceDepositRequest request, {
    String? returnTo,
  }) {
    return _run(() async {
      final response = await _appClient.post<FinanceDepositCreatedModel>(
        '/finance/deposits',
        body: {
          ...request.toJson(),
          if (returnTo != null) 'return_to': returnTo,
        },
        parseJson: FinanceDepositCreatedModel.fromJson,
      );

      return response.data;
    });
  }

  int _clampPerPage(int? perPage) {
    final value = perPage ?? 20;

    if (value < 1) return 1;
    if (value > _config.historyPerPageMax) return _config.historyPerPageMax;

    return value;
  }

  String _withQuery(String path, Map<String, String?> parameters) {
    final query = <String, String>{};

    for (final entry in parameters.entries) {
      final value = entry.value;
      if (value != null && value.isNotEmpty) query[entry.key] = value;
    }

    if (query.isEmpty) return path;

    return '$path?${Uri(queryParameters: query).query}';
  }

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on FinanceError {
      rethrow;
    } on MyHttpException catch (error) {
      throw FinanceError.fromHttp(error);
    } catch (_) {
      throw const FinanceError('server');
    }
  }
}
