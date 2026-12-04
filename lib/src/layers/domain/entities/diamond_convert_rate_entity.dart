import 'package:equatable/equatable.dart';

import 'user_entity.dart';

class DiamondConvertRateEntity extends Equatable {
  final MonetaryZone zone;
  final double unitPrice;
  final String currencyIso;
  final String currencySymbol;
  final double? availableDiamonds;
  final double? totalValue;
  final String? totalValueRaw;

  const DiamondConvertRateEntity({
    required this.zone,
    required this.unitPrice,
    required this.currencyIso,
    required this.currencySymbol,
    this.availableDiamonds,
    this.totalValue,
    this.totalValueRaw,
  });

  @override
  List<Object?> get props => [
        zone,
        unitPrice,
        currencyIso,
        currencySymbol,
        availableDiamonds,
        totalValue,
        totalValueRaw,
      ];
}
