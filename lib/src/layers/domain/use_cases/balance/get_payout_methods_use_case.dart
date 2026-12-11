import '../../entities/payout_method_entity.dart';
import '../../repositories/balance_repository.dart';

class GetPayoutMethodsUseCase {
  final BalanceRepository _repository;

  GetPayoutMethodsUseCase(this._repository);

  Future<PayoutMethodsResultEntity> call({String? countryCode}) async {
    return await _repository.getPayoutMethods(countryCode: countryCode);
  }
}