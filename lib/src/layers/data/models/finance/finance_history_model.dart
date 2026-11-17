import '../../../domain/entities/finance/finance_history_entity.dart';
import 'finance_json.dart';

class FinanceHistoryEntryModel extends FinanceHistoryEntryEntity {
  const FinanceHistoryEntryModel({
    required super.entryUuid,
    required super.type,
    required super.accountType,
    required super.amount,
    required super.unit,
    required super.balanceAfter,
    super.transactionNumber,
    super.date,
    super.label,
    super.counterparty,
    super.reference,
    super.accountNumber,
  });

  factory FinanceHistoryEntryModel.fromJson(Map<String, dynamic> json) {
    return FinanceHistoryEntryModel(
      entryUuid: FinanceJson.string(json['entry_uuid']),
      transactionNumber: FinanceJson.nullableString(json['transaction_number']),
      date: FinanceJson.dateTime(json['date']),
      type: FinanceJson.string(json['type']),
      label: FinanceJson.nullableString(json['label']),
      counterparty: FinanceJson.nullableString(json['counterparty']),
      reference: FinanceJson.nullableString(json['reference']),
      accountType: FinanceJson.string(json['account_type']),
      accountNumber: FinanceJson.nullableString(json['account_number']),
      amount: FinanceJson.amount(json['amount']),
      unit: FinanceJson.string(json['unit']),
      balanceAfter: FinanceJson.amount(json['balance_after']),
    );
  }
}

class FinanceHistoryPageModel extends FinanceHistoryPageEntity {
  const FinanceHistoryPageModel({
    required super.items,
    required super.page,
    required super.perPage,
    required super.total,
  });

  factory FinanceHistoryPageModel.fromJson(Map<String, dynamic> json) {
    final items = FinanceJson.maps(json['items'])
        .map(FinanceHistoryEntryModel.fromJson)
        .toList();

    return FinanceHistoryPageModel(
      items: items,
      page: FinanceJson.integer(json['page'], fallback: 1),
      perPage: FinanceJson.integer(json['per_page'], fallback: items.length),
      total: FinanceJson.integer(json['total'], fallback: items.length),
    );
  }
}
