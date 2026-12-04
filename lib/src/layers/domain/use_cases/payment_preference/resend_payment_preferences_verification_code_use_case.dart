import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../repositories/balance_repository.dart';

typedef ResendPaymentPreferencesParams = ({String uuid});

class ResendPaymentPreferencesVerificationCodeUseCase
    extends UseCase<void, ResendPaymentPreferencesParams> {
  final BalanceRepository _repository;

  const ResendPaymentPreferencesVerificationCodeUseCase(this._repository);

  @override
  Future<void> call(ResendPaymentPreferencesParams params) async {
    return await _repository.resendPaymentPreferencesVerificationCode(
      uuid: params.uuid,
    );
  }
}
