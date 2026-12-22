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

  test('simulateAlu matches addition, bitwise ops, and mode M=1', () {
    final add = simulateAlu(const AluPayload(a: 10, b: 8, s: 0, cin: 1));
    expect(add.f, 3);
    expect(add.cout, 1);
    expect([add.f3, add.f2, add.f1, add.f0], [0, 0, 1, 1]);

    final logicAdd =
        simulateAlu(const AluPayload(a: 10, b: 8, s: 0, cin: 1, m: 1));
    expect(logicAdd.cout, 0);

    final andOp = simulateAlu(const AluPayload(a: 12, b: 10, s: 11, cin: 0));
    expect(andOp.f, 8);
    expect(andOp.cout, 0);

    final orOp = simulateAlu(const AluPayload(a: 12, b: 10, s: 14, cin: 0));
    expect(orOp.f, 14);

    final xorOp = simulateAlu(const AluPayload(a: 12, b: 10, s: 15, cin: 0));
    expect(xorOp.f, 6);
  });

  test('sendAluJson posts uppercase JSON to /calc and parses F/Cout', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'http://192.168.1.50/calc');
      expect(
        jsonDecode(request.body),
        {'A': 3, 'B': 4, 'S': 0, 'Cin': 1, 'M': 1},
      );
      return http.Response(
        jsonEncode({'F': 8, 'Cout': 0}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final result = await sendAluJson(
      'http://192.168.1.50/',
      const AluPayload(a: 3, b: 4, s: 0, cin: 1, m: 1),
      client: client,
    );
    expect(result.f, 8);
    expect(result.f3, 1);
    expect(result.f2, 0);
    expect(result.cout, 0);
  });

  test('sendAluJson surfaces ESP32 error message on HTTP 400', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({'error': 'invalid JSON'}),
        400,
        headers: {'content-type': 'application/json'},
      );
    });

    expect(
      () => sendAluJson(
        '192.168.1.50',
        const AluPayload(a: 0, b: 0, s: 0, cin: 0),
        client: client,
      ),
      throwsA(
        isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('invalid JSON'),
        ),
      ),
    );
  });

  test('pingEsp32 checks connectivity via POST /calc', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'http://192.168.1.50/calc');
      return http.Response(
        jsonEncode({'F': 5, 'Cout': 1}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final result = await pingEsp32('192.168.1.50', client: client);
    expect(result.f, 5);
    expect(result.cout, 1);
  });
}
