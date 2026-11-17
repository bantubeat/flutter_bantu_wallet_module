import 'package:flutter_bantu_wallet_module/src/layers/data/mappers/finance_balance_mapper.dart';
import 'package:flutter_bantu_wallet_module/src/layers/domain/entities/finance/finance_balances_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps finance accounts to the legacy wallet balance', () {
    const balances = FinanceBalancesEntity(
      zone: FinanceZoneEntity(
        code: 'CM',
        name: 'Cameroun',
        currency: 'XAF',
        symbol: 'FCFA',
        decimals: 0,
      ),
      accounts: [
        FinanceAccountEntity(
          type: 'payment',
          number: 'PAY-1',
          unit: 'XAF',
          balance: '1500.5',
        ),
        FinanceAccountEntity(
          type: 'revenue_money',
          number: 'REV-1',
          unit: 'XAF',
          balance: '900',
        ),
        FinanceAccountEntity(
          type: 'revenue_diamonds',
          number: 'DIA-1',
          unit: 'DIAMOND',
          balance: '12',
        ),
        FinanceAccountEntity(
          type: 'revenue_stars',
          number: 'STA-1',
          unit: 'STAR',
          balance: '3',
        ),
        FinanceAccountEntity(
          type: 'bzc',
          number: 'BZC-1',
          unit: 'BZC',
          balance: '42',
        ),
      ],
      moneyPending: '0',
      diamondsPending: '0',
      withdrawalsLockedUntil: null,
      debts: [],
      spendingBlocked: false,
      depositMethods: [],
      diamondsMoneyValue: null,
    );

    final balance = FinanceBalanceMapper.toUserBalance(balances);

    expect(balance.userCurrency, 'XAF');
    expect(balance.userCurrencyBalance, 1500.5);
    expect(balance.xaf, 1500.5);
    expect(balance.eur, 0);
    expect(balance.diamond, 12);
    expect(balance.stars, 3);
    expect(balance.bzc, 42);
    expect(balance.financialWalletNumber, 'PAY-1');
    expect(balance.revenueWalletNumber, 'REV-1');
    expect(balance.revenueUserCurrencyBalance, 900);
    expect(balance.diamondAccountNumber, 'DIA-1');
    expect(balance.starsAccountNumber, 'STA-1');
    expect(balance.beatzcoinWalletNumber, 'BZC-1');
    expect(balance.paymentAccount?.walletNumber, 'PAY-1');
    expect(balance.revenueAccount?.walletNumber, 'REV-1');
    expect(balance.revenueAccount?.diamonds.balance, 12);
    expect(balance.revenueAccount?.stars.balance, 3);
    expect(balance.beatzcoinAccount?.balance, 42);
  });

  test('keeps legacy objects present when accounts are missing', () {
    const balances = FinanceBalancesEntity(
      zone: FinanceZoneEntity(
        code: 'CM',
        name: 'Cameroun',
        currency: 'XAF',
        symbol: 'FCFA',
      ),
      accounts: [],
      moneyPending: '0',
      diamondsPending: '0',
      withdrawalsLockedUntil: null,
      debts: [],
      spendingBlocked: false,
      depositMethods: [],
      diamondsMoneyValue: null,
    );

    final balance = FinanceBalanceMapper.toUserBalance(balances);

    expect(balance.paymentAccount, isNotNull);
    expect(balance.revenueAccount, isNotNull);
    expect(balance.beatzcoinAccount, isNotNull);
    expect(balance.userCurrencyBalance, 0);
  });
}
