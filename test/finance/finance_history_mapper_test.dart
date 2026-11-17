import 'package:flutter_bantu_wallet_module/src/layers/data/mappers/finance_history_mapper.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/financial_transaction_entity.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/finance/finance_history_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps a finance withdrawal entry to a legacy transaction', () {
    final entry = FinanceHistoryEntryEntity(
      entryUuid: 'entry-1',
      transactionNumber: 'TX-1',
      date: DateTime.parse('2026-01-01T10:00:00Z'),
      type: 'withdrawal.card.succeeded',
      label: 'Retrait',
      reference: 'ref-1',
      accountType: 'revenue_money',
      accountNumber: 'REV-1',
      amount: '-500',
      unit: 'XAF',
      balanceAfter: '1000',
    );

    final transaction = FinanceHistoryMapper.toTransaction(entry);

    expect(transaction.uuid, 'entry-1');
    expect(transaction.transactionNumber, 'TX-1');
    expect(transaction.type, EFinancialTxType.withdrawal);
    expect(transaction.status, EFinancialTxStatus.success);
    expect(transaction.amount, -500);
    expect(transaction.inputAmount, 500);
    expect(transaction.oldBalance, 1500);
    expect(transaction.newBalance, 1000);
    expect(transaction.inputCurrency, 'XAF');
    expect(transaction.paymentRef, 'ref-1');
    expect(transaction.description, 'Retrait');
    expect(
      transaction.createdAt.toUtc(),
      DateTime.parse('2026-01-01T10:00:00Z'),
    );
  });

  test('maps deposits and unknown negative entries', () {
    final deposit = FinanceHistoryMapper.toTransaction(
      const FinanceHistoryEntryEntity(
        entryUuid: 'entry-2',
        type: 'deposit.card.succeeded',
        accountType: 'payment',
        amount: '250',
        unit: 'XAF',
        balanceAfter: '1250',
      ),
    );
    final unknownDebit = FinanceHistoryMapper.toTransaction(
      const FinanceHistoryEntryEntity(
        entryUuid: 'entry-3',
        type: 'some.new.operation',
        accountType: 'payment',
        amount: '-10',
        unit: 'XAF',
        balanceAfter: '990',
      ),
    );

    expect(deposit.type, EFinancialTxType.deposit);
    expect(unknownDebit.type, EFinancialTxType.debit);
    expect(unknownDebit.oldBalance, 1000);
  });
}
