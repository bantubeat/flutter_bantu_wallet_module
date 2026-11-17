import '../my_http/my_http.dart';

class FinanceError implements Exception {
  final String code;
  final int? status;
  final Map<String, List<String>> fields;
  final String? message;

  const FinanceError(
    this.code, {
    this.status,
    this.fields = const {},
    this.message,
  });

  bool get isInvalidToken => status == 401 || code == 'invalid_token';

  factory FinanceError.fromHttp(MyHttpException error) {
    final body = error.body;
    final fields = <String, List<String>>{};
    final rawFields = body?['errors'];

    if (rawFields is Map) {
      for (final entry in rawFields.entries) {
        final value = entry.value;
        if (value is List) {
          fields[entry.key.toString()] =
              value.map((item) => item.toString()).toList();
        } else if (value != null) {
          fields[entry.key.toString()] = [value.toString()];
        }
      }
    }

    return FinanceError(
      _codeOf(body, error.statusCode),
      status: error.statusCode,
      fields: fields,
      message: _messageOf(body) ?? error.message,
    );
  }

  static String _codeOf(Map<String, dynamic>? body, int status) {
    final raw = body?['error'];

    if (raw is String && raw.isNotEmpty) return raw;
    if (raw is Map) {
      final code = raw['code'];
      if (code is String && code.isNotEmpty) return code;
    }

    final bodyCode = body?['code'];
    if (bodyCode is String && bodyCode.isNotEmpty) return bodyCode;
    if (status == 0) return 'network';
    if (status == 401) return 'invalid_token';
    if (status == 422) return 'validation';

    return 'server';
  }

  static String? _messageOf(Map<String, dynamic>? body) {
    final error = body?['error'];
    if (error is Map && error['message'] is String) {
      return error['message'] as String;
    }
    final message = body?['message'];
    if (message is String && message.isNotEmpty) return message;

    return null;
  }

  @override
  String toString() => 'FinanceError($code, status: $status)';
}
