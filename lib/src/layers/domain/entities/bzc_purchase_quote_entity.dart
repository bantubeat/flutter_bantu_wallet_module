import 'package:equatable/equatable.dart';

class BzcPurchaseQuoteEntity extends Equatable {
  final double quantity;
  final int? pack;
  final double unitPriceHt;
  final double packDiscountPct;
  final double totalHt;
  final String vatCountry;
  final double vatRatePct;
  final double vatAmount;
  final double totalTtc;
  final String totalTtcRaw;
  final String currency;

  const BzcPurchaseQuoteEntity({
    required this.quantity,
    required this.pack,
    required this.unitPriceHt,
    required this.packDiscountPct,
    required this.totalHt,
    required this.vatCountry,
    required this.vatRatePct,
    required this.vatAmount,
    required this.totalTtc,
    required this.totalTtcRaw,
    required this.currency,
  });

  @override
  List<Object?> get props => [
        quantity,
        pack,
        unitPriceHt,
        packDiscountPct,
        totalHt,
        vatCountry,
        vatRatePct,
        vatAmount,
        totalTtc,
        totalTtcRaw,
        currency,
      ];
}
