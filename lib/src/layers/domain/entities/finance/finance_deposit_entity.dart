import 'package:equatable/equatable.dart';

class FinanceDepositTransactionEntity extends Equatable {
  final String number;
  final String? accountType;
  final String? accountNumber;
  final String? amount;
  final String? unit;

  const FinanceDepositTransactionEntity({
    required this.number,
    this.accountType,
    this.accountNumber,
    this.amount,
    this.unit,
  });

  @override
  List<Object?> get props => [
        number,
        accountType,
        accountNumber,
        amount,
        unit,
      ];
}

class FinanceDepositEntity extends Equatable {
  final String? uuid;
  final String status;
  final String? provider;
  final String? method;
  final String? amount;
  final String? currency;
  final String? creditedAmount;
  final String? creditedCurrency;
  final DateTime? createdAt;
  final DateTime? succeededAt;
  final DateTime? failedAt;
  final List<FinanceDepositTransactionEntity> transactions;

  const FinanceDepositEntity({
    required this.status,
    this.uuid,
    this.provider,
    this.method,
    this.amount,
    this.currency,
    this.creditedAmount,
    this.creditedCurrency,
    this.createdAt,
    this.succeededAt,
    this.failedAt,
    this.transactions = const [],
  });

  @override
  List<Object?> get props => [
        uuid,
        status,
        provider,
        method,
        amount,
        currency,
        creditedAmount,
        creditedCurrency,
        createdAt,
        succeededAt,
        failedAt,
        transactions,
      ];
}

class FinanceDepositsPageEntity extends Equatable {
  final List<FinanceDepositEntity> items;
  final int page;
  final int perPage;
  final int total;

  const FinanceDepositsPageEntity({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
  });

  @override
  List<Object?> get props => [items, page, perPage, total];
}

class FinanceDepositEstimateEntity extends Equatable {
  final String method;
  final String amount;
  final String currency;
  final String? feeEstimate;
  final String? estimatedCredit;
  final String? feesPaidBy;

  const FinanceDepositEstimateEntity({
    required this.method,
    required this.amount,
    required this.currency,
    this.feeEstimate,
    this.estimatedCredit,
    this.feesPaidBy,
  });

  @override
  List<Object?> get props => [
        method,
        amount,
        currency,
        feeEstimate,
        estimatedCredit,
        feesPaidBy,
      ];
}

class FinanceDepositCreatedEntity extends Equatable {
  final FinanceDepositEntity deposit;
  final String? checkoutUrl;
  final String? paymentLink;
  final String? approvalUrl;
  final String? clientSecret;
  final String? feeEstimate;
  final String? estimatedCredit;

  const FinanceDepositCreatedEntity({
    required this.deposit,
    this.checkoutUrl,
    this.paymentLink,
    this.approvalUrl,
    this.clientSecret,
    this.feeEstimate,
    this.estimatedCredit,
  });

  String? get paymentUrl => checkoutUrl ?? paymentLink ?? approvalUrl;

  @override
  List<Object?> get props => [
        deposit,
        checkoutUrl,
        paymentLink,
        approvalUrl,
        clientSecret,
        feeEstimate,
        estimatedCredit,
      ];
}

class FinanceDepositRequest {
  final String method;
  final String amount;
  final String clientReference;
  final String? googlePayToken;
  final String? applePayToken;
  final String? email;
  final String? phoneNumber;
  final String? name;

  const FinanceDepositRequest({
    required this.method,
    required this.amount,
    required this.clientReference,
    this.googlePayToken,
    this.applePayToken,
    this.email,
    this.phoneNumber,
    this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'amount': amount,
      'client_reference': clientReference,
      if (googlePayToken != null) 'google_pay_token': googlePayToken,
      if (applePayToken != null) 'apple_pay_token': applePayToken,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (name != null) 'name': name,
    };
  }
}
