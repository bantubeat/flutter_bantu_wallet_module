class MonetizationAccountModel {
  final String uuid;
  final String accountType;
  final String fiscalIdNumber;
  final String documentUrl;
  final String status;
  final String numberMasked;
  final String holderName;
  final bool isActive;
  final bool otpVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MonetizationAccountModel({
    required this.uuid,
    required this.accountType,
    required this.status,
    this.fiscalIdNumber = '',
    this.documentUrl = '',
    this.numberMasked = '',
    this.holderName = '',
    this.isActive = false,
    this.otpVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  factory MonetizationAccountModel.fromJson(Map<String, dynamic> json) {
    return MonetizationAccountModel(
      uuid: _parseString(json['uuid']),
      accountType: _parseString(json['account_type']),
      fiscalIdNumber: _parseString(json['fiscal_id_number']),
      documentUrl: _parseString(json['document_url']),
      status: _parseString(json['status']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  factory MonetizationAccountModel.fromTaxIdentityJson(
    Map<String, dynamic> json,
  ) {
    return MonetizationAccountModel(
      uuid: _parseString(json['uuid'] ?? json['id']),
      accountType: _parseString(json['account_type']),
      fiscalIdNumber: _parseString(json['fiscal_id_number']),
      documentUrl: _parseString(json['document_url']),
      status: _parseString(json['status']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['centrale_notified_at'] ?? json['updated_at']),
    );
  }

  factory MonetizationAccountModel.fromPayoutJson(Map<String, dynamic> json) {
    return MonetizationAccountModel(
      uuid: _parseString(json['uuid']),
      accountType: _parseString(json['method']),
      status: _parseString(json['status']),
      numberMasked: _parseString(json['number_masked']),
      holderName: _parseString(json['holder_name']),
      isActive: json['is_active'] as bool? ?? false,
      otpVerified: json['otp_verified'] as bool? ?? false,
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['verified_at']),
    );
  }

  static String _parseString(dynamic value, {String defaultValue = ''}) {
    if (value == null) return defaultValue;
    return value.toString();
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  bool get isApproved => status.toLowerCase() == 'approved';
}
