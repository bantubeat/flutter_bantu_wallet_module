import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_revenue_entity.dart';
import '../../repositories/finance_repository.dart';

class GetFinanceRevenueSummaryUseCase
    implements
        UseCase<FinanceRevenueSummaryEntity, GetFinanceRevenueSummaryParams> {
  final FinanceRepository _repository;

  const GetFinanceRevenueSummaryUseCase(this._repository);

  @override
  Future<FinanceRevenueSummaryEntity> call(params) {
    return _repository.getRevenueSummary(year: params.year);
  }
}

class GetFinanceRevenueSummaryParams extends Equatable {
  final int year;

  const GetFinanceRevenueSummaryParams({required this.year});

  @override
  List<Object?> get props => [year];
}
