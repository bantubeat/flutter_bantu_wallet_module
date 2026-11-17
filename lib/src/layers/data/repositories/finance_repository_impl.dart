import '../../domain/entities/finance/finance_balances_entity.dart';
import '../../domain/entities/finance/finance_deposit_entity.dart';
import '../../domain/entities/finance/finance_history_entity.dart';
import '../../domain/entities/finance/finance_revenue_entity.dart';
import '../../domain/repositories/finance_repository.dart';
import '../data_sources/finance_api_data_source.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final FinanceApiDataSource _dataSource;

  const FinanceRepositoryImpl(this._dataSource);

  @override
  Future<FinanceBalancesEntity> getBalances() => _dataSource.getBalances();

  @override
  Future<FinanceHistoryPageEntity> getHistory({
    int page = 1,
    int? perPage,
    FinanceHistoryFilters filters = const FinanceHistoryFilters(),
  }) {
    return _dataSource.getHistory(
      page: page,
      perPage: perPage,
      filters: filters,
    );
  }

  @override
  Future<FinanceRevenueSummaryEntity> getRevenueSummary({required int year}) {
    return _dataSource.getRevenueSummary(year: year);
  }

  @override
  Future<FinanceDepositsPageEntity> getDeposits({
    int page = 1,
    int? perPage,
  }) {
    return _dataSource.getDeposits(page: page, perPage: perPage);
  }

  @override
  Future<FinanceDepositEstimateEntity> estimateDeposit({
    required String method,
    required String amount,
  }) {
    return _dataSource.estimateDeposit(method: method, amount: amount);
  }

  @override
  Future<FinanceDepositEntity> getDeposit(String uuid) {
    return _dataSource.getDeposit(uuid);
  }

  @override
  Future<FinanceDepositCreatedEntity> createDeposit(
    FinanceDepositRequest request, {
    required String idempotencyKey,
    String? returnTo,
  }) {
    return _dataSource.createDeposit(
      request,
      idempotencyKey: idempotencyKey,
      returnTo: returnTo,
    );
  }
}
