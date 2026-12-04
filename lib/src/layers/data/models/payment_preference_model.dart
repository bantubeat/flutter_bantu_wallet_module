import '../../domain/entities/enums/e_account_type.dart';
import '../../domain/entities/payment_preference_entity.dart';

class PaymentPreferenceModel extends PaymentPreferenceEntity {
  const PaymentPreferenceModel({
    required super.uuid,
    required super.userId,
    required super.accountType,
    required super.isVerified,
    super.detailCountry,
    super.detailOperator,
    super.detailBankName,
    super.firstName,
    super.lastName,
    super.birthDate,
    super.street,
    super.city,
    super.postalCode,
    super.detailName,
    super.detailPhone,
    super.detailEmail,
    super.detailIban,
    super.detailBic,
    super.verificationCode,
    super.createdAt,
    super.updatedAt,
  });

  factory PaymentPreferenceModel.fromPayoutJson(Map<String, dynamic> json) {
    final method = json['method']?.toString() ?? '';
    final numberMasked = json['number_masked']?.toString();
    return PaymentPreferenceModel(
      uuid: json['uuid']?.toString() ?? '',
      userId: 0,
      accountType: _accountTypeFromMethod(method),
      isVerified: json['otp_verified'] as bool? ?? false,
      detailName: json['holder_name']?.toString(),
      detailPhone: method == 'bank' ? null : numberMasked,
      detailIban: method == 'bank' ? numberMasked : null,
      detailCountry: json['country']?.toString(),
      detailOperator: json['operator']?.toString(),
      detailBankName: json['bank']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['verified_at']?.toString() ?? ''),
    );
  }

  factory PaymentPreferenceModel.fromPayoutPreferenceJson(
    Map<String, dynamic> raw,
  ) {
    final wrapped = raw['preference'] ?? raw['payout_preference'];
    final json = wrapped is Map
        ? Map<String, dynamic>.from(wrapped)
        : raw;
    final detailName = <String>[
      if (json['first_name'] != null) json['first_name'].toString(),
      if (json['last_name'] != null) json['last_name'].toString(),
    ].join(' ').trim();
    return PaymentPreferenceModel(
      uuid: (json['id'] ?? json['uuid'] ?? '').toString(),
      userId: json['user_id'] is int ? json['user_id'] as int : 0,
      accountType: _accountTypeFromMethod(json['method']?.toString() ?? ''),
      isVerified: json['pushed_to_central_at'] != null ||
          json['status'] == 'pushed_to_central',
      detailName: detailName.isEmpty ? null : detailName,
      detailPhone: json['detail_phone']?.toString(),
      detailIban: json['detail_iban']?.toString(),
      detailBic: json['detail_bic']?.toString(),
      detailCountry: json['detail_country']?.toString(),
      detailOperator: json['detail_operator']?.toString(),
      detailBankName: json['detail_bank_name']?.toString(),
      firstName: json['first_name']?.toString(),
      lastName: json['last_name']?.toString(),
      birthDate: DateTime.tryParse(json['birth_date']?.toString() ?? ''),
      street: json['street']?.toString(),
      city: json['city']?.toString(),
      postalCode: json['postal_code']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
    );
  }

  static EAccountType _accountTypeFromMethod(String method) => switch (method) {
        'bank' => EAccountType.bankTransfer,
        'paypal' => EAccountType.paypal,
        _ => EAccountType.mobile,
      };

  factory PaymentPreferenceModel.fromJson(Map<String, dynamic> json) {
    return PaymentPreferenceModel(
      uuid: json['uuid'],
      userId: json['user_id'],
      detailName: json['detail_name'],
      detailPhone: json['detail_phone'],
      detailEmail: json['detail_email'],
      detailIban: json['detail_iban'],
      detailBic: json['detail_bic'],
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? ''),
      accountType: EAccountType.fromString(json['account_type']),
      detailCountry: json['detail_country'],
      detailOperator: json['detail_operator'],
      detailBankName: json['detail_bank_name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      birthDate: DateTime.tryParse(json['birth_date'] ?? ''),
      street: json['street'],
      city: json['city'],
      postalCode: json['postal_code'],
      isVerified: int.tryParse(json['is_verified']?.toString() ?? '') == 1,
      verificationCode: json['verification_code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'user_id': userId,
      'detail_name': detailName,
      'detail_phone': detailPhone,
      'detail_email': detailEmail,
      'detail_iban': detailIban,
      'detail_bic': detailBic,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'account_type': accountType.value,
      'detail_country': detailCountry,
      'detail_operator': detailOperator,
      'detail_bank_name': detailBankName,
      'first_name': firstName,
      'last_name': lastName,
      'birth_date': birthDate?.toIso8601String(),
      'street': street,
      'city': city,
      'postal_code': postalCode,
      'is_verified': isVerified ? 1 : 0,
      'verification_code': verificationCode,
    };
  }
}
