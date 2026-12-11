import 'package:equatable/equatable.dart';

class PayoutOperatorEntity extends Equatable {
  final String name;
  final String code;

  const PayoutOperatorEntity({required this.name, required this.code});

  @override
  List<Object?> get props => [name, code];
}

class PayoutBankEntity extends Equatable {
  final String name;
  final String code;

  const PayoutBankEntity({required this.name, required this.code});

  @override
  List<Object?> get props => [name, code];
}

class PayoutMethodEntity extends Equatable {
  final String type;
  final String label;
  final List<PayoutOperatorEntity> operators;
  final List<PayoutBankEntity> banks;
  final String? numberPattern;
  final String? numberFormat;
  final bool bankFreeText;

  const PayoutMethodEntity({
    required this.type,
    this.label = '',
    this.operators = const [],
    this.banks = const [],
    this.numberPattern,
    this.numberFormat,
    this.bankFreeText = true,
  });

  @override
  List<Object?> get props =>
      [type, label, operators, banks, numberPattern, numberFormat, bankFreeText];
}

class PayoutMethodsResultEntity extends Equatable {
  final String countryCode;
  final String? pspFallback;
  final List<PayoutMethodEntity> methods;

  const PayoutMethodsResultEntity({
    required this.countryCode,
    this.pspFallback,
    this.methods = const [],
  });

  PayoutMethodEntity? get mobileMoneyMethod =>
      methods.where((m) => m.type == 'mobile_money').firstOrNull;

  PayoutMethodEntity? get bankMethod =>
      methods.where((m) => m.type == 'bank').firstOrNull;

  List<PayoutOperatorEntity> get mobileMoneyOperators =>
      mobileMoneyMethod?.operators ?? const [];

  List<PayoutBankEntity> get banks => bankMethod?.banks ?? const [];

  bool get hasMobileMoney => mobileMoneyMethod != null;

  @override
  List<Object?> get props => [countryCode, pspFallback, methods];
}