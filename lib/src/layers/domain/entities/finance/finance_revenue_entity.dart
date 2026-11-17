import 'package:equatable/equatable.dart';

class FinanceRevenueTypeEntity extends Equatable {
  final String type;
  final int count;
  final String gross;
  final String commission;
  final String fee;
  final String grossUnit;
  final String net;
  final String unit;
  final String? moneyValue;
  final String? moneyCurrency;

  const FinanceRevenueTypeEntity({
    required this.type,
    required this.count,
    required this.gross,
    required this.commission,
    required this.fee,
    required this.grossUnit,
    required this.net,
    required this.unit,
    this.moneyValue,
    this.moneyCurrency,
  });

  @override
  List<Object?> get props => [
        type,
        count,
        gross,
        commission,
        fee,
        grossUnit,
        net,
        unit,
        moneyValue,
        moneyCurrency,
      ];
}

class FinanceRevenueMonthEntity extends Equatable {
  final String month;
  final List<FinanceRevenueTypeEntity> types;

  const FinanceRevenueMonthEntity({
    required this.month,
    required this.types,
  });

  @override
  List<Object?> get props => [month, types];
}

class FinanceRevenueSummaryEntity extends Equatable {
  final int year;
  final String timezone;
  final String currency;
  final List<FinanceRevenueMonthEntity> months;
  final List<FinanceRevenueTypeEntity> yearTotals;
  final String total;
  final String totalCurrency;

  const FinanceRevenueSummaryEntity({
    required this.year,
    required this.timezone,
    required this.currency,
    required this.months,
    required this.yearTotals,
    required this.total,
    required this.totalCurrency,
  });

  @override
  List<Object?> get props => [
        year,
        timezone,
        currency,
        months,
        yearTotals,
        total,
        totalCurrency,
      ];
}
