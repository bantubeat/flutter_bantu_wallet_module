import '../../../domain/entities/finance/finance_deposit_entity.dart';
import 'finance_json.dart';

class FinanceDepositTransactionModel extends FinanceDepositTransactionEntity {
  const FinanceDepositTransactionModel({
    required super.number,
    super.accountType,
    super.accountNumber,
    super.amount,
    super.unit,
  });

  factory FinanceDepositTransactionModel.fromJson(Map<String, dynamic> json) {
    return FinanceDepositTransactionModel(
      number: FinanceJson.string(json['number']),
      accountType: FinanceJson.nullableString(json['account_type']),
      accountNumber: FinanceJson.nullableString(json['account_number']),
      amount: FinanceJson.nullableAmount(json['amount']),
      unit: FinanceJson.nullableString(json['unit']),
    );
  }
}

class FinanceDepositModel extends FinanceDepositEntity {
  const FinanceDepositModel({
    required super.status,
    super.uuid,
    super.provider,
    super.method,
    super.amount,
    super.currency,
    super.creditedAmount,
    super.creditedCurrency,
    super.createdAt,
    super.succeededAt,
    super.failedAt,
    super.transactions,
  });

  factory FinanceDepositModel.fromJson(Map<String, dynamic> json) {
    final nested = json['deposit'];
    final depositJson = nested is Map ? FinanceJson.map(nested) : json;
    final amount = depositJson['amount'];
    final amountJson = amount is Map ? FinanceJson.map(amount) : null;

    return FinanceDepositModel(
      uuid: FinanceJson.nullableString(depositJson['uuid']),
      status: FinanceJson.string(depositJson['status']),
      provider: FinanceJson.nullableString(depositJson['provider']),
      method: FinanceJson.nullableString(depositJson['method']),
      amount: amountJson == null
          ? FinanceJson.nullableAmount(amount)
          : FinanceJson.nullableAmount(amountJson['amount']),
      currency: amountJson == null
          ? FinanceJson.nullableString(depositJson['currency'])
          : FinanceJson.nullableString(amountJson['currency']),
      creditedAmount:
          FinanceJson.nullableAmount(depositJson['credited_amount']),
      creditedCurrency:
          FinanceJson.nullableString(depositJson['credited_currency']),
      createdAt: FinanceJson.dateTime(depositJson['created_at']),
      succeededAt: FinanceJson.dateTime(depositJson['succeeded_at']),
      failedAt: FinanceJson.dateTime(depositJson['failed_at']),
      transactions: FinanceJson.maps(depositJson['transactions'])
          .map(FinanceDepositTransactionModel.fromJson)
          .toList(),
    );
  }
}

class FinanceDepositsPageModel extends FinanceDepositsPageEntity {
  const FinanceDepositsPageModel({
    required super.items,
    required super.page,
    required super.perPage,
    required super.total,
  });

  factory FinanceDepositsPageModel.fromJson(Map<String, dynamic> json) {
    final items = FinanceJson.maps(json['items'])
        .map(FinanceDepositModel.fromJson)
        .toList();

    return FinanceDepositsPageModel(
      items: items,
      page: FinanceJson.integer(json['page'], fallback: 1),
      perPage: FinanceJson.integer(json['per_page'], fallback: items.length),
      total: FinanceJson.integer(json['total'], fallback: items.length),
    );
  }
}

class FinanceDepositEstimateModel extends FinanceDepositEstimateEntity {
  const FinanceDepositEstimateModel({
    required super.method,
    required super.amount,
    required super.currency,
    super.feeEstimate,
    super.estimatedCredit,
    super.feesPaidBy,
  });

  factory FinanceDepositEstimateModel.fromJson(Map<String, dynamic> json) {
    return FinanceDepositEstimateModel(
      method: FinanceJson.string(json['method']),
      amount: FinanceJson.amount(json['amount']),
      currency: FinanceJson.string(json['currency']),
      feeEstimate: FinanceJson.nullableAmount(json['fee_estimate']),
      estimatedCredit: FinanceJson.nullableAmount(json['estimated_credit']),
      feesPaidBy: FinanceJson.nullableString(json['fees_paid_by']),
    );
  }
}

class FinanceDepositCreatedModel extends FinanceDepositCreatedEntity {
  const FinanceDepositCreatedModel({
    required super.deposit,
    super.checkoutUrl,
    super.paymentLink,
    super.approvalUrl,
    super.clientSecret,
    super.feeEstimate,
    super.estimatedCredit,
  });

  factory FinanceDepositCreatedModel.fromJson(Map<String, dynamic> json) {
    final nested = json['deposit'];
    final depositJson = nested is Map ? FinanceJson.map(nested) : json;

    return FinanceDepositCreatedModel(
      deposit: FinanceDepositModel.fromJson(depositJson),
      checkoutUrl: FinanceJson.nullableString(
        json['checkout_url'] ?? depositJson['checkout_url'],
      ),
      paymentLink: FinanceJson.nullableString(
        json['payment_link'] ?? depositJson['payment_link'],
      ),
      approvalUrl: FinanceJson.nullableString(
        json['approval_url'] ?? depositJson['approval_url'],
      ),
      clientSecret: FinanceJson.nullableString(
        json['client_secret'] ?? depositJson['client_secret'],
      ),
      feeEstimate: FinanceJson.nullableAmount(json['fee_estimate']),
      estimatedCredit: FinanceJson.nullableAmount(json['estimated_credit']),
    );
  }
}
