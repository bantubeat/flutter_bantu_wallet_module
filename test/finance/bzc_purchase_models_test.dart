import 'package:flutter_bantu_wallet_module/src/layers/data/models/bzc_purchase_quote_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/exchange_transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a BZC purchase quote', () {
    final quote = BzcPurchaseQuoteModel.fromJson({
      'quantity': 100,
      'pack': null,
      'unit_price_ht': '3.2800',
      'pack_discount_pct': '0.0000',
      'total_ht': '328',
      'vat_country': 'CM',
      'vat_rate_pct': '19.2500',
      'vat_amount': '63',
      'total_ttc': '391',
      'currency': 'XAF',
    });

    expect(quote.quantity, 100);
    expect(quote.unitPriceHt, 3.28);
    expect(quote.totalHt, 328);
    expect(quote.vatAmount, 63);
    expect(quote.totalTtc, 391);
    expect(quote.totalTtcRaw, '391');
    expect(quote.currency, 'XAF');
  });

  test('maps a finance BZC purchase response', () {
    final purchase = ExchangeTransactionModel.fromFinanceBzcPurchase({
      'purchase': {
        'uuid': '01933b1e-7c2a-7d40-9a51-6f0e8b2c4d10',
        'quantity': 100,
        'pack': null,
        'unit_price_ht': '3.2800',
        'total_ht': '328',
        'vat_country': 'CM',
        'vat_rate_pct': '19.2500',
        'vat_amount': '63',
        'total_ttc': '391',
        'currency': 'XAF',
        'created_at': '2026-11-14T10:00:00Z',
      },
      'balances': {},
    });

    expect(purchase.transactionNumber, '01933b1e-7c2a-7d40-9a51-6f0e8b2c4d10');
    expect(purchase.bzcAmount, 100);
    expect(purchase.fiatAmount, 391);
    expect(purchase.localAmount, 391);
    expect(purchase.localCurrencyIso, 'XAF');
    expect(purchase.tvaAmount, 63);
    expect(purchase.createdAt, DateTime.parse('2026-11-14T10:00:00Z'));
  });
}
