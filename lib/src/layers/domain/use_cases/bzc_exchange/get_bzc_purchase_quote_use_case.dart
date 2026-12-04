import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../entities/bzc_purchase_quote_entity.dart';
import '../../repositories/exchange_repository.dart';

class GetBzcPurchaseQuoteUseCase
    implements UseCase<BzcPurchaseQuoteEntity, int> {
  final ExchangeRepository _repository;

  const GetBzcPurchaseQuoteUseCase(this._repository);

  @override
  Future<BzcPurchaseQuoteEntity> call(int quantity) {
    return _repository.getBzcPurchaseQuote(quantity: quantity);
  }
}
