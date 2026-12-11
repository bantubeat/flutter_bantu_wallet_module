import '../../domain/entities/kyc_session_entity.dart';

class KycSessionModel extends KycSessionEntity {
  const KycSessionModel({
    required super.verificationUrl,
    super.uuid,
    super.diditSessionId,
    super.status,
  });

  factory KycSessionModel.fromJson(Map<String, dynamic> json) {
    final session = (json['kyc_session'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final kyc = (json['kyc'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};

    final verificationUrl =
        (session['url'] ?? json['verification_url']) as String? ?? '';
    final rawStatus = (kyc['status'] ?? session['didit_status']) as String?;
    final normalizedStatus = rawStatus?.toLowerCase().trim();
    const pendingStatuses = {
      'pending',
      'in progress',
      'in_progress',
      'in review',
      'in_review',
      'not started',
      'not_started',
      'none',
      'created',
    };
    final status = (normalizedStatus == null || pendingStatuses.contains(normalizedStatus))
        ? 'PENDING'
        : rawStatus;

    return KycSessionModel(
      uuid: (session['uuid'] ?? kyc['uuid']) as String?,
      diditSessionId:
          (session['didit_session_id'] ?? kyc['didit_session_id']) as String?,
      status: status,
      verificationUrl: verificationUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kyc': {
        if (uuid != null) 'uuid': uuid,
        if (diditSessionId != null) 'didit_session_id': diditSessionId,
        if (status != null) 'status': status,
      },
      'verification_url': verificationUrl,
    };
  }
}
