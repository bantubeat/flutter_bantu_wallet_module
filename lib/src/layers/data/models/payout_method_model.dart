import '../../domain/entities/payout_method_entity.dart';

class PayoutOperatorModel extends PayoutOperatorEntity {
  const PayoutOperatorModel({
    required super.name,
    required super.code,
  });

  factory PayoutOperatorModel.fromJson(Map<String, dynamic> json) {
    return PayoutOperatorModel(
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
    );
  }
}

class PayoutBankModel extends PayoutBankEntity {
  const PayoutBankModel({required super.name, required super.code});

  factory PayoutBankModel.fromJson(Map<String, dynamic> json) {
    return PayoutBankModel(
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
    );
  }
}

class PayoutMethodModel extends PayoutMethodEntity {
  const PayoutMethodModel({
    required super.type,
    super.label,
    super.operators,
    super.banks,
    super.numberPattern,
    super.numberFormat,
    super.bankFreeText,
  });

  factory PayoutMethodModel.fromJson(Map<String, dynamic> json) {
    final rawOperators = (json['operators'] as List?) ?? const [];
    final rawBanks = (json['banks'] as List?) ?? const [];
    return PayoutMethodModel(
      type: (json['method'] ?? json['type']) as String? ?? '',
      label: json['label'] as String? ?? '',
      numberPattern: json['number_pattern'] as String?,
      numberFormat: json['number_format'] as String?,
      bankFreeText: json['bank_free_text'] as bool? ?? true,
      operators: rawOperators
          .map((e) => PayoutOperatorModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      banks: rawBanks
          .map((e) => PayoutBankModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PayoutMethodsResultModel extends PayoutMethodsResultEntity {
  const PayoutMethodsResultModel({
    required super.countryCode,
    super.pspFallback,
    super.methods,
  });

  factory PayoutMethodsResultModel.fromJson(Map<String, dynamic> json) {
    final rawMethods = (json['methods'] as List?) ?? const [];
    return PayoutMethodsResultModel(
      countryCode: (json['country'] ?? json['country_code']) as String? ?? '',
      pspFallback: json['psp_fallback'] as String?,
      methods: rawMethods
          .map((e) => PayoutMethodModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}