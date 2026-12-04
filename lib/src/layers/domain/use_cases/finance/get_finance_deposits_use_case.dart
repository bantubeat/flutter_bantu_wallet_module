import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_deposit_entity.dart';
import '../../repositories/finance_repository.dart';

class GetFinanceDepositsUseCase
    implements UseCase<FinanceDepositsPageEntity, GetFinanceDepositsParams> {
  final FinanceRepository _repository;

  const GetFinanceDepositsUseCase(this._repository);

  @override
  Future<FinanceDepositsPageEntity> call(params) {
    return _repository.getDeposits(
      page: params.page,
      perPage: params.perPage,
    );
  }
}

class GetFinanceDepositsParams extends Equatable {
  final int page;
  final int? perPage;

  const GetFinanceDepositsParams({
    this.page = 1,
    this.perPage,
  });

  @override
  List<Object?> get props => [page, perPage];
}
