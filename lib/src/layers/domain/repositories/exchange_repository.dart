import '../entities/bzc_purchase_quote_entity.dart';
import '../entities/exchange_transaction_entity.dart';

abstract class ExchangeRepository {
  Future<BzcPurchaseQuoteEntity> getBzcPurchaseQuote({
    required int quantity,
  });

  Future<ExchangeTransactionEntity> purchaseTokenPack({
    required double tokenCount,
    required String expectedTotalTtc,
    required String clientReference,
  });
}
