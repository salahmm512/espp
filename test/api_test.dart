import 'dart:convert';

import 'package:esp32_alu_studio/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('clamp4Bit keeps values in 0..15 and defaults invalid to 0', () {
    expect(clamp4Bit(-3), 0);
    expect(clamp4Bit(0), 0);
    expect(clamp4Bit(7), 7);
    expect(clamp4Bit(25), 15);
    expect(clamp4Bit('12'), 12);
    expect(clamp4Bit('abc'), 0);
    expect(clamp4Bit(null), 0);
  });

  test('toBin4 formats 4-bit binary string', () {
    expect(toBin4(0), '0000');
    expect(toBin4(5), '0101');
    expect(toBin4(15), '1111');
    expect(toBin4(16), '0000');
  });

  test('simulateAlu matches addition and bitwise ops', () {
    final add = simulateAlu(const AluPayload(a: 10, b: 8, s: 0, cin: 1));
    expect(add.f, 3);
    expect(add.cout, 1);
    expect([add.f3, add.f2, add.f1, add.f0], [0, 0, 1, 1]);

    final andOp = simulateAlu(const AluPayload(a: 12, b: 10, s: 11, cin: 0));
    expect(andOp.f, 8);
    expect(andOp.cout, 0);

    final orOp = simulateAlu(const AluPayload(a: 12, b: 10, s: 14, cin: 0));
    expect(orOp.f, 14);

    final xorOp = simulateAlu(const AluPayload(a: 12, b: 10, s: 15, cin: 0));
    expect(xorOp.f, 6);
  });

  test('sendAluJson posts payload and parses ESP32 response', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'http://192.168.4.1/alu');
      expect(jsonDecode(request.body), {'a': 3, 'b': 4, 's': 0, 'cin': 1});
      return http.Response(
        jsonEncode({'f': 8, 'f0': 0, 'f1': 0, 'f2': 0, 'f3': 1, 'cout': 0}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final result = await sendAluJson(
      'http://192.168.4.1/',
      const AluPayload(a: 3, b: 4, s: 0, cin: 1),
      client: client,
    );
    expect(result.f, 8);
    expect(result.f3, 1);
    expect(result.cout, 0);
  });
}
