import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_deposit_entity.dart';
import '../../repositories/finance_repository.dart';

class EstimateFinanceDepositUseCase
    implements
        UseCase<FinanceDepositEstimateEntity, EstimateFinanceDepositParams> {
  final FinanceRepository _repository;

  const EstimateFinanceDepositUseCase(this._repository);

  @override
  Future<FinanceDepositEstimateEntity> call(params) {
    return _repository.estimateDeposit(
      method: params.method,
      amount: params.amount,
    );
  }
}

class EstimateFinanceDepositParams extends Equatable {
  final String method;
  final String amount;

  const EstimateFinanceDepositParams({
    required this.method,
    required this.amount,
  });

  @override
  List<Object?> get props => [method, amount];
}
