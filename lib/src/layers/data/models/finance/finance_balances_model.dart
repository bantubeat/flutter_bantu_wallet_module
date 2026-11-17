import '../../../domain/entities/finance/finance_balances_entity.dart';
import 'finance_json.dart';

class FinanceZoneModel extends FinanceZoneEntity {
  const FinanceZoneModel({
    required super.code,
    required super.name,
    required super.currency,
    required super.symbol,
    super.decimals,
  });

  factory FinanceZoneModel.fromJson(Map<String, dynamic> json) {
    return FinanceZoneModel(
      code: FinanceJson.string(json['code']),
      name: FinanceJson.string(json['name']),
      currency: FinanceJson.string(json['currency']),
      symbol: FinanceJson.string(json['symbol']),
      decimals: json['decimals'] == null
          ? null
          : FinanceJson.integer(json['decimals']),
    );
  }
}

class FinanceAccountModel extends FinanceAccountEntity {
  const FinanceAccountModel({
    required super.type,
    required super.unit,
    required super.balance,
    super.number,
  });

  factory FinanceAccountModel.fromJson(Map<String, dynamic> json) {
    return FinanceAccountModel(
      type: FinanceJson.string(json['type']),
      number: FinanceJson.nullableString(json['number']),
      unit: FinanceJson.string(json['unit']),
      balance: FinanceJson.amount(json['balance']),
    );
  }
}

class FinanceDebtModel extends FinanceDebtEntity {
  const FinanceDebtModel({
    super.accountType,
    super.amount,
    super.unit,
  });

  factory FinanceDebtModel.fromJson(Map<String, dynamic> json) {
    return FinanceDebtModel(
      accountType: FinanceJson.nullableString(json['account_type']),
      amount: FinanceJson.nullableAmount(json['amount']),
      unit: FinanceJson.nullableString(json['unit']),
    );
  }
}

class FinanceDepositMethodModel extends FinanceDepositMethodEntity {
  const FinanceDepositMethodModel({
    required super.method,
    super.provider,
    super.webOnly,
  });

  factory FinanceDepositMethodModel.fromJson(dynamic value) {
    if (value is String) {
      return FinanceDepositMethodModel(method: value);
    }

    final json = FinanceJson.map(value);

    return FinanceDepositMethodModel(
      method: FinanceJson.string(json['method']),
      provider: FinanceJson.nullableString(json['provider']),
      webOnly: FinanceJson.boolean(json['web_only']),
    );
  }
}

class FinanceBalancesModel extends FinanceBalancesEntity {
  const FinanceBalancesModel({
    required super.zone,
    required super.accounts,
    required super.moneyPending,
    required super.diamondsPending,
    required super.withdrawalsLockedUntil,
    required super.debts,
    required super.spendingBlocked,
    required super.depositMethods,
    super.diamondsMoneyValue,
  });

  factory FinanceBalancesModel.fromJson(Map<String, dynamic> json) {
    return FinanceBalancesModel(
      zone: FinanceZoneModel.fromJson(FinanceJson.map(json['zone'])),
      accounts: FinanceJson.maps(json['accounts'])
          .map(FinanceAccountModel.fromJson)
          .toList(),
      moneyPending: FinanceJson.amount(json['money_pending']),
      diamondsPending: FinanceJson.amount(json['diamonds_pending']),
      withdrawalsLockedUntil:
          FinanceJson.dateTime(json['withdrawals_locked_until']),
      debts: FinanceJson.maps(json['debts'])
          .map(FinanceDebtModel.fromJson)
          .toList(),
      spendingBlocked: FinanceJson.boolean(json['spending_blocked']),
      depositMethods: FinanceJson.list(json['deposit_methods'])
          .map(FinanceDepositMethodModel.fromJson)
          .where((method) => method.method.isNotEmpty)
          .toList(),
      diamondsMoneyValue:
          FinanceJson.nullableAmount(json['diamonds_money_value']),
    );
  }
}
