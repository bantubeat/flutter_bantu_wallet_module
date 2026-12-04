import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/finance/finance_balances_entity.dart';
import '../../repositories/finance_repository.dart';

class GetFinanceBalancesUseCase
    extends UseCase<FinanceBalancesEntity, NoParms> {
  final FinanceRepository _repository;

  const GetFinanceBalancesUseCase(this._repository);

  @override
  Future<FinanceBalancesEntity> call(params) => _repository.getBalances();
}
