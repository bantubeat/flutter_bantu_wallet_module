import '../../../domain/entities/finance/finance_revenue_entity.dart';
import 'finance_json.dart';

class FinanceRevenueTypeModel extends FinanceRevenueTypeEntity {
  const FinanceRevenueTypeModel({
    required super.type,
    required super.count,
    required super.gross,
    required super.commission,
    required super.fee,
    required super.grossUnit,
    required super.net,
    required super.unit,
    super.moneyValue,
    super.moneyCurrency,
  });

  factory FinanceRevenueTypeModel.fromJson(Map<String, dynamic> json) {
    return FinanceRevenueTypeModel(
      type: FinanceJson.string(json['type']),
      count: FinanceJson.integer(json['count']),
      gross: FinanceJson.amount(json['gross']),
      commission: FinanceJson.amount(json['commission']),
      fee: FinanceJson.amount(json['fee']),
      grossUnit: FinanceJson.string(json['gross_unit']),
      net: FinanceJson.amount(json['net']),
      unit: FinanceJson.string(json['unit']),
      moneyValue: FinanceJson.nullableAmount(json['money_value']),
      moneyCurrency: FinanceJson.nullableString(json['money_currency']),
    );
  }
}

class FinanceRevenueMonthModel extends FinanceRevenueMonthEntity {
  const FinanceRevenueMonthModel({
    required super.month,
    required super.types,
  });

  factory FinanceRevenueMonthModel.fromJson(Map<String, dynamic> json) {
    return FinanceRevenueMonthModel(
      month: FinanceJson.string(json['month']),
      types: FinanceJson.maps(json['types'])
          .map(FinanceRevenueTypeModel.fromJson)
          .toList(),
    );
  }
}

class FinanceRevenueSummaryModel extends FinanceRevenueSummaryEntity {
  const FinanceRevenueSummaryModel({
    required super.year,
    required super.timezone,
    required super.currency,
    required super.months,
    required super.yearTotals,
    required super.total,
    required super.totalCurrency,
  });

  factory FinanceRevenueSummaryModel.fromJson(Map<String, dynamic> json) {
    final total = json['total'];
    final totalJson = total is Map ? FinanceJson.map(total) : null;

    return FinanceRevenueSummaryModel(
      year: FinanceJson.integer(json['year']),
      timezone: FinanceJson.string(json['timezone']),
      currency: FinanceJson.string(json['currency']),
      months: FinanceJson.maps(json['months'])
          .map(FinanceRevenueMonthModel.fromJson)
          .toList(),
      yearTotals: FinanceJson.maps(json['year_totals'])
          .map(FinanceRevenueTypeModel.fromJson)
          .toList(),
      total: totalJson == null
          ? FinanceJson.amount(total)
          : FinanceJson.amount(totalJson['amount']),
      totalCurrency: totalJson == null
          ? FinanceJson.string(json['currency'])
          : FinanceJson.string(totalJson['currency']),
    );
  }
}
