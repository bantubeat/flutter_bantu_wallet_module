import 'package:equatable/equatable.dart';

class FinanceHistoryEntryEntity extends Equatable {
  final String entryUuid;
  final String? transactionNumber;
  final DateTime? date;
  final String type;
  final String? label;
  final String? counterparty;
  final String? reference;
  final String accountType;
  final String? accountNumber;
  final String amount;
  final String unit;
  final String balanceAfter;

  const FinanceHistoryEntryEntity({
    required this.entryUuid,
    required this.type,
    required this.accountType,
    required this.amount,
    required this.unit,
    required this.balanceAfter,
    this.transactionNumber,
    this.date,
    this.label,
    this.counterparty,
    this.reference,
    this.accountNumber,
  });

  @override
  List<Object?> get props => [
        entryUuid,
        transactionNumber,
        date,
        type,
        label,
        counterparty,
        reference,
        accountType,
        accountNumber,
        amount,
        unit,
        balanceAfter,
      ];
}

class FinanceHistoryPageEntity extends Equatable {
  final List<FinanceHistoryEntryEntity> items;
  final int page;
  final int perPage;
  final int total;

  const FinanceHistoryPageEntity({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
  });

  @override
  List<Object?> get props => [items, page, perPage, total];
}

class FinanceHistoryFilters {
  final String? accountType;
  final String? type;
  final String? from;
  final String? to;

  const FinanceHistoryFilters({
    this.accountType,
    this.type,
    this.from,
    this.to,
  });
}
