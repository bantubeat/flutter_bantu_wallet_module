import '../../domain/entities/finance/finance_balances_entity.dart';
import '../../domain/entities/user_balance_entity.dart';

class FinanceBalanceMapper {
  FinanceBalanceMapper._();

  static UserBalanceEntity toUserBalance(FinanceBalancesEntity balances) {
    final currency = balances.zone.currency;
    final payment = balances.accountOf('payment');
    final revenueMoney = balances.accountOf('revenue_money');
    final revenueDiamonds = balances.accountOf('revenue_diamonds');
    final revenueStars = balances.accountOf('revenue_stars');
    final bzc = balances.accountOf('bzc');

    final paymentBalance = _double(payment?.balance);
    final revenueBalance = _double(revenueMoney?.balance);
    final diamondBalance = _double(revenueDiamonds?.balance);
    final starsBalance = _double(revenueStars?.balance);
    final bzcBalance = _double(bzc?.balance);

    return UserBalanceEntity(
      bzc: bzcBalance,
      eur: currency == 'EUR' ? paymentBalance : 0,
      xaf: currency == 'XAF' ? paymentBalance : 0,
      diamond: diamondBalance,
      stars: starsBalance,
      userCurrency: currency,
      userCurrencyCode: currency,
      userCurrencyBalance: paymentBalance,
      financialWalletNumber: payment?.number ?? '',
      beatzcoinWalletNumber: bzc?.number ?? '',
      revenueWalletNumber: revenueMoney?.number ?? '',
      revenueBalanceEur: currency == 'EUR' ? revenueBalance : 0,
      revenueUserCurrencyBalance: revenueBalance,
      diamondAccountNumber: revenueDiamonds?.number ?? '',
      starsAccountNumber: revenueStars?.number ?? '',
      paymentAccount: PaymentAccountEntity(
        walletNumber: payment?.number ?? '',
        balanceEur: currency == 'EUR' ? paymentBalance : 0,
        userCurrency: currency,
        userCurrencyCode: currency,
        userCurrencyBalance: paymentBalance,
      ),
      revenueAccount: RevenueAccountEntity(
        walletNumber: revenueMoney?.number ?? '',
        balanceEur: currency == 'EUR' ? revenueBalance : 0,
        userCurrency: currency,
        userCurrencyCode: currency,
        userCurrencyBalance: revenueBalance,
        diamonds: RevenueSubAccountEntity(
          accountNumber: revenueDiamonds?.number ?? '',
          balance: diamondBalance,
        ),
        stars: RevenueSubAccountEntity(
          accountNumber: revenueStars?.number ?? '',
          balance: starsBalance,
        ),
      ),
      beatzcoinAccount: BeatzcoinAccountEntity(
        walletNumber: bzc?.number ?? '',
        balance: bzcBalance,
      ),
    );
  }

  static double _double(String? value) {
    if (value == null) return 0;

    return double.tryParse(value) ?? 0;
  }
}
