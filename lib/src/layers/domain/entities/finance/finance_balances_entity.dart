import 'package:equatable/equatable.dart';

class FinanceZoneEntity extends Equatable {
  final String code;
  final String name;
  final String currency;
  final String symbol;
  final int? decimals;

  const FinanceZoneEntity({
    required this.code,
    required this.name,
    required this.currency,
    required this.symbol,
    this.decimals,
  });

  @override
  List<Object?> get props => [code, name, currency, symbol, decimals];
}

class FinanceAccountEntity extends Equatable {
  final String type;
  final String? number;
  final String unit;
  final String balance;

  const FinanceAccountEntity({
    required this.type,
    required this.unit,
    required this.balance,
    this.number,
  });

  @override
  List<Object?> get props => [type, number, unit, balance];
}

class FinanceDebtEntity extends Equatable {
  final String? accountType;
  final String? amount;
  final String? unit;

  const FinanceDebtEntity({
    this.accountType,
    this.amount,
    this.unit,
  });

  @override
  List<Object?> get props => [accountType, amount, unit];
}

class FinanceDepositMethodEntity extends Equatable {
  final String method;
  final String? provider;
  final bool webOnly;

  const FinanceDepositMethodEntity({
    required this.method,
    this.provider,
    this.webOnly = false,
  });

  @override
  List<Object?> get props => [method, provider, webOnly];
}

class FinanceBalancesEntity extends Equatable {
  final FinanceZoneEntity zone;
  final List<FinanceAccountEntity> accounts;
  final String moneyPending;
  final String diamondsPending;
  final DateTime? withdrawalsLockedUntil;
  final List<FinanceDebtEntity> debts;
  final bool spendingBlocked;
  final List<FinanceDepositMethodEntity> depositMethods;
  final String? diamondsMoneyValue;

  const FinanceBalancesEntity({
    required this.zone,
    required this.accounts,
    required this.moneyPending,
    required this.diamondsPending,
    required this.withdrawalsLockedUntil,
    required this.debts,
    required this.spendingBlocked,
    required this.depositMethods,
    required this.diamondsMoneyValue,
  });

  FinanceAccountEntity? accountOf(String type) {
    for (final account in accounts) {
      if (account.type == type) return account;
    }

    return null;
  }

  @override
  List<Object?> get props => [
        zone,
        accounts,
        moneyPending,
        diamondsPending,
        withdrawalsLockedUntil,
        debts,
        spendingBlocked,
        depositMethods,
        diamondsMoneyValue,
      ];
}
