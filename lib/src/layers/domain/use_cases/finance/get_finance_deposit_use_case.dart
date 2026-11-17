import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_deposit_entity.dart';
import '../../repositories/finance_repository.dart';

class GetFinanceDepositUseCase
    implements UseCase<FinanceDepositEntity, GetFinanceDepositParams> {
  final FinanceRepository _repository;

  const GetFinanceDepositUseCase(this._repository);

  @override
  Future<FinanceDepositEntity> call(params) {
    return _repository.getDeposit(params.uuid);
  }
}

class GetFinanceDepositParams extends Equatable {
  final String uuid;

  const GetFinanceDepositParams({required this.uuid});

  @override
  List<Object?> get props => [uuid];
}
