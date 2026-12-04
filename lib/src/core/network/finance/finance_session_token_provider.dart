import '../my_http/my_http.dart';
import 'finance_config.dart';
import 'finance_error.dart';

class _HeldToken {
  final String token;
  final DateTime expiresAt;

  const _HeldToken(this.token, this.expiresAt);
}

class FinanceSessionTokenProvider {
  final WalletHttpClient _client;
  final FinanceConfig _config;

  String? _token;
  DateTime? _expiresAt;
  Future<String>? _pending;
  int _generation = 0;

  FinanceSessionTokenProvider({
    required WalletHttpClient client,
    required FinanceConfig config,
  })  : _client = client,
        _config = config;

  Future<String> token({bool renew = false}) {
    final held = _token;
    final expiresAt = _expiresAt;

    if (!renew &&
        held != null &&
        expiresAt != null &&
        expiresAt.difference(DateTime.now()) > _config.tokenRenewMargin) {
      return Future.value(held);
    }

    final pending = _pending;
    if (pending != null) return pending;

    final generation = _generation;
    late final Future<String> next;
    next = _askToken().then((answer) {
      if (generation == _generation) {
        _token = answer.token;
        _expiresAt = answer.expiresAt;
      }

      return answer.token;
    }).whenComplete(() {
      if (identical(_pending, next)) _pending = null;
    });

    _pending = next;

    return next;
  }

  Future<String?> refresh() async {
    clear();

    try {
      return await token(renew: true);
    } catch (_) {
      return null;
    }
  }

  void clear() {
    _generation++;
    _token = null;
    _expiresAt = null;
    _pending = null;
  }

  Future<_HeldToken> _askToken() async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        _config.sessionTokenPath,
        parseJson: (json) => json,
      );
      final data = response.data;
      final token = data['token'];

      if (token is! String || token.isEmpty) {
        throw const FinanceError('server');
      }

      return _HeldToken(token, _expiryOf(data));
    } on FinanceError {
      rethrow;
    } on MyHttpException catch (error) {
      throw FinanceError.fromHttp(error);
    } catch (_) {
      throw const FinanceError('network');
    }
  }

  DateTime _expiryOf(Map<String, dynamic>? answer) {
    final expiresIn = answer?['expires_in'];
    if (expiresIn is num && expiresIn > 0) {
      return DateTime.now().add(Duration(seconds: expiresIn.toInt()));
    }

    final expiresAt = answer?['expires_at'];
    if (expiresAt is String) {
      final parsed = DateTime.tryParse(expiresAt);
      if (parsed != null) return parsed;
    }

    return DateTime.now().add(_config.tokenDefaultLifetime);
  }
}
