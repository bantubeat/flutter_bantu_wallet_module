import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_history_entity.dart';
import '../../repositories/finance_repository.dart';

class GetFinanceHistoryUseCase
    implements UseCase<FinanceHistoryPageEntity, GetFinanceHistoryParams> {
  final FinanceRepository _repository;

  const GetFinanceHistoryUseCase(this._repository);

  @override
  Future<FinanceHistoryPageEntity> call(params) {
    return _repository.getHistory(
      page: params.page,
      perPage: params.perPage,
      filters: params.filters,
    );
  }
}

class GetFinanceHistoryParams extends Equatable {
  final int page;
  final int? perPage;
  final FinanceHistoryFilters filters;

  const GetFinanceHistoryParams({
    this.page = 1,
    this.perPage,
    this.filters = const FinanceHistoryFilters(),
  });

  @override
  List<Object?> get props => [page, perPage, filters];
}
