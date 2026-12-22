import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

const Duration kRequestTimeout = Duration(seconds: 4);

/// Clamps any numeric or string input into the 4-bit unsigned range (0–15).
int clamp4Bit(Object? value) {
  final int? parsed =
      value is int ? value : int.tryParse(value?.toString() ?? '');
  if (parsed == null) return 0;
  return parsed.clamp(0, 15).toInt();
}

/// Formats the lowest 4 bits of [n] as a zero-padded binary string.
String toBin4(int n) => (n & 15).toRadixString(2).padLeft(4, '0');

Uri _makeUrl(String ip, String path) {
  final clean = ip
      .trim()
      .replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')
      .replaceFirst(RegExp(r'/+$'), '');
  return Uri.parse('http://$clean$path');
}

class AluPayload {
  const AluPayload({
    required this.a,
    required this.b,
    required this.s,
    required this.cin,
  });

  final int a;
  final int b;
  final int s;
  final int cin;

  Map<String, int> toJson() => {
        'a': a,
        'b': b,
        's': s,
        'cin': cin,
      };
}

class AluResult {
  const AluResult({
    required this.f,
    required this.f0,
    required this.f1,
    required this.f2,
    required this.f3,
    required this.cout,
  });

  final int f;
  final int f0;
  final int f1;
  final int f2;
  final int f3;
  final int cout;

  factory AluResult.fromJson(Map<String, dynamic> json) {
    final f = (json['f'] as num?)?.toInt() ?? 0;
    return AluResult(
      f: f,
      f0: (json['f0'] as num?)?.toInt() ?? ((f >> 0) & 1),
      f1: (json['f1'] as num?)?.toInt() ?? ((f >> 1) & 1),
      f2: (json['f2'] as num?)?.toInt() ?? ((f >> 2) & 1),
      f3: (json['f3'] as num?)?.toInt() ?? ((f >> 3) & 1),
      cout: (json['cout'] as num?)?.toInt() ?? 0,
    );
  }
}

Future<Map<String, dynamic>> _fetchJson(
  Uri uri, {
  http.Client? client,
  bool isPost = false,
  Map<String, dynamic>? body,
}) async {
  final httpClient = client ?? http.Client();
  final shouldClose = client == null;
  try {
    final Future<http.Response> request = isPost
        ? httpClient.post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
        : httpClient.get(uri);

    final response = await request.timeout(kRequestTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const FormatException('Invalid JSON object response');
  } on TimeoutException {
    throw Exception('انتهت مهلة الاتصال بالـ ESP32');
  } finally {
    if (shouldClose) {
      httpClient.close();
    }
  }
}

Future<Map<String, dynamic>> pingEsp32(
  String ip, {
  http.Client? client,
}) {
  return _fetchJson(_makeUrl(ip, '/ping'), client: client);
}

Future<AluResult> sendAluJson(
  String ip,
  AluPayload payload, {
  http.Client? client,
}) async {
  final json = await _fetchJson(
    _makeUrl(ip, '/alu'),
    client: client,
    isPost: true,
    body: payload.toJson(),
  );
  return AluResult.fromJson(json);
}

/// محاكاة بسيطة لتجربة التطبيق بدون توصيل الـ ESP32
AluResult simulateAlu(AluPayload payload) {
  int res = payload.a + payload.b + payload.cin;
  if (payload.s == 11) {
    res = payload.a & payload.b;
  } else if (payload.s == 14) {
    res = payload.a | payload.b;
  } else if (payload.s == 15) {
    res = payload.a ^ payload.b;
  }

  final f = res & 15;
  return AluResult(
    f: f,
    f0: (f >> 0) & 1,
    f1: (f >> 1) & 1,
    f2: (f >> 2) & 1,
    f3: (f >> 3) & 1,
    cout: res > 15 ? 1 : 0,
  );
}
