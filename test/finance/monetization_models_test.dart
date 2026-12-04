import 'package:flutter_bantu_wallet_module/src/layers/data/models/diamond_convert_rate_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/kyc_session_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps a finance KYC session response', () {
    final session = KycSessionModel.fromJson({
      'kyc_session': {
        'uuid': '01933b1e-7c2a-7d40-9a51-6f0e8b2c4d10',
        'url': 'https://verify.didit.me/session/abc',
        'didit_status': 'Not Started',
      },
      'kyc': {
        'status': 'pending',
      },
    });

    expect(session.uuid, '01933b1e-7c2a-7d40-9a51-6f0e8b2c4d10');
    expect(session.status, 'pending');
    expect(session.verificationUrl, 'https://verify.didit.me/session/abc');
    expect(session.sessionToken, 'abc');
  });

  test('maps a finance diamond conversion quote', () {
    final quote = DiamondConvertRateModel.fromFinanceQuote({
      'quote': {
        'diamonds': '10.0000',
        'diamond_net_price_ht': '26.4860',
        'conversion_fee_pct': '0.0000',
        'value': '264',
        'currency': 'XAF',
        'vat_country': 'CM',
        'credited_to_revenue': '264',
      },
    });

    expect(quote.availableDiamonds, 10);
    expect(quote.unitPrice, 26.4);
    expect(quote.totalValue, 264);
    expect(quote.totalValueRaw, '264');
    expect(quote.currencyIso, 'XAF');
    expect(quote.currencySymbol, 'FCFA');
  });
}
