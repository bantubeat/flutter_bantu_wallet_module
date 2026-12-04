import '../../domain/entities/bzc_purchase_quote_entity.dart';
import '../../domain/entities/exchange_transaction_entity.dart';
import '../../domain/repositories/exchange_repository.dart';
import '../data_sources/bantubeat_api_data_source.dart';

class ExchangeRepositoryImpl extends ExchangeRepository {
  final BantubeatApiDataSource _apiDataSource;

  ExchangeRepositoryImpl(this._apiDataSource);

  @override
  Future<BzcPurchaseQuoteEntity> getBzcPurchaseQuote({
    required int quantity,
  }) {
    return _apiDataSource.get$financeBzcQuote(quantity);
  }

  @override
  Future<ExchangeTransactionEntity> purchaseTokenPack({
    required double tokenCount,
    required String expectedTotalTtc,
    required String clientReference,
  }) {
    return _apiDataSource.post$financeBzcPurchase(
      quantity: tokenCount.toInt(),
      expectedTotalTtc: expectedTotalTtc,
      clientReference: clientReference,
    );
  }
}
