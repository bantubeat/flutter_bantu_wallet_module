import '../../domain/entities/financial_transaction_entity.dart';
import '../../domain/entities/finance/finance_history_entity.dart';
import '../models/financial_transaction_model.dart';

class FinanceHistoryMapper {
  FinanceHistoryMapper._();

  static List<FinancialTransactionEntity> toTransactions(
    FinanceHistoryPageEntity page,
  ) {
    return page.items.map(toTransaction).toList();
  }

  static FinancialTransactionModel toTransaction(
    FinanceHistoryEntryEntity entry,
  ) {
    final amount = _double(entry.amount);
    final newBalance = _double(entry.balanceAfter);
    final oldBalance = newBalance - amount;
    final date = entry.date?.toLocal() ?? DateTime.now();

    return FinancialTransactionModel(
      id: entry.entryUuid.hashCode & 0x7fffffff,
      uuid: entry.entryUuid,
      userId: -1,
      type: _typeOf(entry.type, amount),
      oldBalance: oldBalance,
      newBalance: newBalance,
      amount: amount,
      inputAmount: amount.abs(),
      inputCurrency: entry.unit,
      paymentMethod: entry.type,
      status: _statusOf(entry.type),
      createdAt: date,
      updatedAt: date,
      paymentRef: entry.reference ?? '',
      transactionNumber: entry.transactionNumber ?? entry.entryUuid,
      description: entry.label ?? entry.counterparty ?? entry.type,
    );
  }

  static EFinancialTxType _typeOf(String rawType, double amount) {
    final type = rawType.toUpperCase();

    if (type.startsWith('DEPOSIT')) return EFinancialTxType.deposit;
    if (type.startsWith('WITHDRAWAL')) return EFinancialTxType.withdrawal;
    if (type == 'INTERNAL_IN' || type.endsWith('.IN') || type.endsWith('_IN')) {
      return EFinancialTxType.internalIn;
    }
    if (type == 'INTERNAL_OUT' ||
        type.endsWith('.OUT') ||
        type.endsWith('_OUT')) {
      return EFinancialTxType.internalOut;
    }
    if (amount < 0) return EFinancialTxType.debit;

    return EFinancialTxType.credit;
  }

  static EFinancialTxStatus _statusOf(String rawType) {
    final type = rawType.toUpperCase();

    if (type.contains('FAILED')) return EFinancialTxStatus.failed;
    if (type.contains('PENDING')) return EFinancialTxStatus.pending;

    return EFinancialTxStatus.success;
  }

  static double _double(String? value) {
    if (value == null) return 0;

    return double.tryParse(value) ?? 0;
  }
}
