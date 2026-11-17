import '../entities/finance/finance_balances_entity.dart';
import '../entities/finance/finance_deposit_entity.dart';
import '../entities/finance/finance_history_entity.dart';
import '../entities/finance/finance_revenue_entity.dart';

abstract class FinanceRepository {
  Future<FinanceBalancesEntity> getBalances();

  Future<FinanceHistoryPageEntity> getHistory({
    int page = 1,
    int? perPage,
    FinanceHistoryFilters filters = const FinanceHistoryFilters(),
  });

  Future<FinanceRevenueSummaryEntity> getRevenueSummary({required int year});

  Future<FinanceDepositsPageEntity> getDeposits({
    int page = 1,
    int? perPage,
  });

  Future<FinanceDepositEstimateEntity> estimateDeposit({
    required String method,
    required String amount,
  });

  Future<FinanceDepositEntity> getDeposit(String uuid);

  Future<FinanceDepositCreatedEntity> createDeposit(
    FinanceDepositRequest request, {
    required String idempotencyKey,
    String? returnTo,
  });
}
