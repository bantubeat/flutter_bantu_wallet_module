class FinanceJson {
  FinanceJson._();

  static String string(dynamic value, {String fallback = ''}) {
    if (value is String) return value;
    if (value == null) return fallback;

    return value.toString();
  }

  static String? nullableString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;

    return value.toString();
  }

  static int integer(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;

    return fallback;
  }

  static double decimal(dynamic value, {double fallback = 0}) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;

    return fallback;
  }

  static String amount(dynamic value, {String fallback = '0'}) {
    if (value is String && value.isNotEmpty) return value;
    if (value is num) return value.toString();
    if (value == null) return fallback;

    return value.toString();
  }

  static String? nullableAmount(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;

    return value.toString();
  }

  static bool boolean(dynamic value, {bool fallback = false}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) return value.toLowerCase() == 'true';

    return fallback;
  }

  static DateTime? dateTime(dynamic value) {
    if (value is! String) return null;

    return DateTime.tryParse(value);
  }

  static Map<String, dynamic> map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);

    return const {};
  }

  static List<dynamic> list(dynamic value) {
    if (value is List) return value;

    return const [];
  }

  static List<Map<String, dynamic>> maps(dynamic value) {
    return list(value).whereType<Map>().map(Map<String, dynamic>.from).toList();
  }
}
