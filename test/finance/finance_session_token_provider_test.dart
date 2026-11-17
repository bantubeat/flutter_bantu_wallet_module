import 'package:flutter_bantu_wallet_module/src/core/network/finance/finance_config.dart';
import 'package:flutter_bantu_wallet_module/src/core/network/finance/finance_error.dart';
import 'package:flutter_bantu_wallet_module/src/core/network/finance/finance_session_token_provider.dart';
import 'package:flutter_bantu_wallet_module/src/core/network/my_http/my_http.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const config = FinanceConfig(
    clientBaseUrl: 'https://pay.test/api/v1/client',
    sessionTokenBaseUrl: 'https://api.test/api',
  );

  test('caches the session token until renewal', () async {
    final client = _FakeTokenClient();
    final provider = FinanceSessionTokenProvider(
      client: client,
      config: config,
    );

    expect(await provider.token(), 'token-1');
    expect(await provider.token(), 'token-1');
    expect(client.calls, 1);

    client.nextToken = 'token-2';
    expect(await provider.token(renew: true), 'token-2');
    expect(client.calls, 2);
  });

  test('refresh asks for a new token and clear forgets the current one',
      () async {
    final client = _FakeTokenClient();
    final provider = FinanceSessionTokenProvider(
      client: client,
      config: config,
    );

    await provider.token();
    client.nextToken = 'token-2';
    expect(await provider.refresh(), 'token-2');

    provider.clear();
    client.nextToken = 'token-3';
    expect(await provider.token(), 'token-3');
    expect(client.calls, 3);
  });

  test('maps session token http errors to finance errors', () async {
    final client = _FakeTokenClient()
      ..error = const MyHttpUnauthorizedException(
        body: {'error': 'invalid_token'},
      );
    final provider = FinanceSessionTokenProvider(
      client: client,
      config: config,
    );

    await expectLater(
      provider.token(),
      throwsA(
        isA<FinanceError>()
            .having((error) => error.code, 'code', 'invalid_token')
            .having((error) => error.status, 'status', 401),
      ),
    );
  });
}

class _FakeTokenClient extends WalletHttpClient {
  _FakeTokenClient() : super(baseUrl: 'https://api.test/api');

  int calls = 0;
  String nextToken = 'token-1';
  MyHttpException? error;

  @override
  Future<MyHttpResponse<T>> post<T>(
    String endpoint, {
    dynamic body,
    Map<String, String>? headers,
    T Function(dynamic)? parseRaw,
    T Function(Map<String, dynamic>)? parseJson,
    T Function(List<dynamic>)? parseList,
  }) async {
    calls++;

    final failure = error;
    if (failure != null) throw failure;

    final json = <String, dynamic>{
      'token': nextToken,
      'expires_in': 900,
    };

    return MyHttpResponse<T>(
      statusCode: 200,
      data: parseJson!(json),
    );
  }

  @override
  Future<MyHttpResponse<T>> fetch<T>({
    required String method,
    required String endpoint,
    Map<String, String>? headers,
    T Function(dynamic)? parseRaw,
    T Function(Map<String, dynamic>)? parseJson,
    T Function(List<dynamic>)? parseList,
    dynamic body,
  }) {
    throw UnimplementedError();
  }

  @override
  void close() {}
}
