import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_balances_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_deposit_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_history_model.dart';
import 'package:flutter_bantu_wallet_module/src/layers/data/models/finance/finance_revenue_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the balances answer', () {
    final balances = FinanceBalancesModel.fromJson({
      'zone': {
        'code': 'CM',
        'name': 'Cameroun',
        'currency': 'XAF',
        'symbol': 'FCFA',
        'decimals': 0,
      },
      'accounts': [
        {
          'type': 'payment',
          'number': 'PAY-1',
          'unit': 'XAF',
          'balance': '1500.5',
        },
      ],
      'money_pending': '0',
      'diamonds_pending': '0',
      'withdrawals_locked_until': null,
      'debts': [
        {
          'account_type': 'payment',
          'amount': '10',
          'unit': 'XAF',
        },
      ],
      'spending_blocked': true,
      'deposit_methods': [
        'card',
        {
          'method': 'flutterwave',
          'provider': 'flutterwave',
          'web_only': true,
        },
      ],
      'diamonds_money_value': '100',
    });

    expect(balances.zone.currency, 'XAF');
    expect(balances.accounts.single.balance, '1500.5');
    expect(balances.debts.single.amount, '10');
    expect(balances.spendingBlocked, isTrue);
    expect(balances.depositMethods.first.method, 'card');
    expect(balances.depositMethods.last.webOnly, isTrue);
    expect(balances.diamondsMoneyValue, '100');
  });

  test('parses the history page', () {
    final page = FinanceHistoryPageModel.fromJson({
      'items': [
        {
          'entry_uuid': 'entry-1',
          'transaction_number': 'TX-1',
          'date': '2026-01-01T10:00:00Z',
          'type': 'deposit.card.succeeded',
          'label': 'Depot',
          'counterparty': null,
          'reference': 'ref-1',
          'account_type': 'payment',
          'account_number': 'PAY-1',
          'amount': '500',
          'unit': 'XAF',
          'balance_after': '1500',
        },
      ],
      'page': 1,
      'per_page': 20,
      'total': 1,
    });

    final entry = page.items.single;

    expect(entry.entryUuid, 'entry-1');
    expect(entry.transactionNumber, 'TX-1');
    expect(entry.date, DateTime.parse('2026-01-01T10:00:00Z'));
    expect(entry.amount, '500');
    expect(entry.balanceAfter, '1500');
    expect(page.total, 1);
  });

  test('parses a created deposit', () {
    final created = FinanceDepositCreatedModel.fromJson({
      'deposit': {
        'uuid': 'deposit-1',
        'status': 'pending',
        'provider': 'stripe',
        'method': 'card',
        'amount': '500',
        'currency': 'XAF',
        'credited_amount': null,
        'credited_currency': null,
        'created_at': '2026-01-01T10:00:00Z',
        'transactions': [],
      },
      'checkout_url': 'https://pay.test/checkout',
      'fee_estimate': '0',
      'estimated_credit': '500',
    });

    expect(created.deposit.uuid, 'deposit-1');
    expect(created.deposit.status, 'pending');
    expect(created.deposit.amount, '500');
    expect(created.paymentUrl, 'https://pay.test/checkout');
    expect(created.estimatedCredit, '500');
  });

  test('parses a deposit wrapped in a deposit key', () {
    final deposit = FinanceDepositModel.fromJson({
      'deposit': {
        'uuid': 'deposit-2',
        'status': 'succeeded',
        'provider': 'flutterwave',
        'method': 'flutterwave',
        'amount': '105',
        'currency': 'XAF',
        'credited_amount': '105',
        'credited_currency': 'XAF',
        'created_at': '2026-11-16T11:36:51Z',
        'transactions': [
          {
            'number': 'FTB-1',
            'account_type': 'payment',
            'account_number': 'PAY-1',
            'amount': '105',
            'unit': 'XAF',
          },
        ],
      },
    });

    expect(deposit.uuid, 'deposit-2');
    expect(deposit.status, 'succeeded');
    expect(deposit.amount, '105');
    expect(deposit.creditedAmount, '105');
    expect(deposit.transactions.single.number, 'FTB-1');
  });

  test('parses the revenue summary', () {
    final summary = FinanceRevenueSummaryModel.fromJson({
      'year': 2026,
      'timezone': 'Africa/Douala',
      'currency': 'XAF',
      'months': [
        {
          'month': '2026-01',
          'types': [
            {
              'type': 'gift',
              'count': 2,
              'gross': '10',
              'commission': '1',
              'fee': '0',
              'gross_unit': 'BZC',
              'net': '9',
              'unit': 'DIAMOND',
              'money_value': '900',
              'money_currency': 'XAF',
            },
          ],
        },
      ],
      'year_totals': [],
      'total': {'amount': '900', 'currency': 'XAF'},
      'other_currencies': [],
    });

    expect(summary.year, 2026);
    expect(summary.months.single.month, '2026-01');
    expect(summary.months.single.types.single.net, '9');
    expect(summary.total, '900');
    expect(summary.totalCurrency, 'XAF');
  });
}
