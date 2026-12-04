import '../../domain/entities/diamond_convert_rate_entity.dart';
import '../../domain/entities/user_entity.dart';

class DiamondConvertRateModel extends DiamondConvertRateEntity {
  const DiamondConvertRateModel({
    required super.zone,
    required super.unitPrice,
    required super.currencyIso,
    required super.currencySymbol,
    super.availableDiamonds,
    super.totalValue,
    super.totalValueRaw,
  });

  factory DiamondConvertRateModel.fromJson(Map<String, dynamic> json) {
    return DiamondConvertRateModel(
      zone: json['zone'] != null
          ? MonetaryZone.fromJson(json['zone'] as Map<String, dynamic>)
          : const MonetaryZone(
              id: 0,
              name: '',
              currencyIso: '',
              currencyName: '',
              currencySymbol: '',
            ),
      unitPrice: _toDouble(json['unit_price']),
      currencyIso: json['currency_iso'] as String? ?? '',
      currencySymbol: json['currency_symbol'] as String? ?? '',
    );
  }

  factory DiamondConvertRateModel.fromFinanceQuote(Map<String, dynamic> json) {
    final quote = (json['quote'] as Map?)?.cast<String, dynamic>() ?? json;
    final diamonds = _toDouble(quote['diamonds']);
    final totalValue = _toDouble(quote['value']);
    final netUnitPrice = _toDouble(quote['diamond_net_price_ht']);
    final unitPrice = diamonds > 0 ? totalValue / diamonds : netUnitPrice;
    final currency = quote['currency']?.toString() ?? '';
    final currencySymbol = _currencySymbol(currency);

    return DiamondConvertRateModel(
      zone: MonetaryZone(
        id: 0,
        name: quote['vat_country']?.toString() ?? '',
        currencyIso: currency,
        currencyName: currency,
        currencySymbol: currencySymbol,
      ),
      unitPrice: unitPrice,
      currencyIso: currency,
      currencySymbol: currencySymbol,
      availableDiamonds: diamonds,
      totalValue: totalValue,
      totalValueRaw: quote['value']?.toString(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  static String _currencySymbol(String currency) {
    switch (currency.toUpperCase()) {
      case 'XAF':
      case 'XOF':
        return 'FCFA';
      case 'EUR':
        return '€';
      case 'USD':
        return r'$';
      case 'GBP':
        return '£';
      default:
        return currency;
    }
  }
}
