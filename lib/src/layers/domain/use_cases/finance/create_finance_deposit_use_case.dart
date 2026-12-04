import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_deposit_entity.dart';
import '../../repositories/finance_repository.dart';

class CreateFinanceDepositUseCase
    implements
        UseCase<FinanceDepositCreatedEntity, CreateFinanceDepositParams> {
  final FinanceRepository _repository;

  const CreateFinanceDepositUseCase(this._repository);

  @override
  Future<FinanceDepositCreatedEntity> call(params) {
    return _repository.createDeposit(
      params.request,
      returnTo: params.returnTo,
    );
  }
}

class CreateFinanceDepositParams extends Equatable {
  final FinanceDepositRequest request;
  final String? returnTo;

  const CreateFinanceDepositParams({
    required this.request,
    this.returnTo,
  });

  @override
  List<Object?> get props => [request, returnTo];
}
