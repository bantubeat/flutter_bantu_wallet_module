import '../../domain/entities/bzc_purchase_quote_entity.dart';

class BzcPurchaseQuoteModel extends BzcPurchaseQuoteEntity {
  const BzcPurchaseQuoteModel({
    required super.quantity,
    required super.pack,
    required super.unitPriceHt,
    required super.packDiscountPct,
    required super.totalHt,
    required super.vatCountry,
    required super.vatRatePct,
    required super.vatAmount,
    required super.totalTtc,
    required super.totalTtcRaw,
    required super.currency,
  });

  factory BzcPurchaseQuoteModel.fromJson(Map<String, dynamic> json) {
    final totalTtcRaw = json['total_ttc'].toString();
    return BzcPurchaseQuoteModel(
      quantity: (json['quantity'] as num).toDouble(),
      pack: (json['pack'] as num?)?.toInt(),
      unitPriceHt: double.parse(json['unit_price_ht'].toString()),
      packDiscountPct: double.parse(json['pack_discount_pct'].toString()),
      totalHt: double.parse(json['total_ht'].toString()),
      vatCountry: json['vat_country'] as String? ?? '',
      vatRatePct: double.parse(json['vat_rate_pct'].toString()),
      vatAmount: double.parse(json['vat_amount'].toString()),
      totalTtc: double.parse(totalTtcRaw),
      totalTtcRaw: totalTtcRaw,
      currency: json['currency'] as String? ?? '',
    );
  }
}
