import 'package:equatable/equatable.dart';
import 'package:flutter_bantu_wallet_module/src/core/use_cases/use_case.dart';

import '../../repositories/balance_repository.dart';

class ConvertDiamondsParams extends Equatable {
  final String expectedValue;
  final String clientReference;

  const ConvertDiamondsParams({
    required this.expectedValue,
    required this.clientReference,
  });

  @override
  List<Object?> get props => [expectedValue, clientReference];
}

class ConvertDiamondsUseCase implements UseCase<void, ConvertDiamondsParams> {
  final BalanceRepository _repository;

  const ConvertDiamondsUseCase(this._repository);

  @override
  Future<void> call(ConvertDiamondsParams params) {
    return _repository.convertDiamonds(
      expectedValue: params.expectedValue,
      clientReference: params.clientReference,
    );
  }
}
