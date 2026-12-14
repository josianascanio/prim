import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:primware/API/token.api.dart';
import 'package:primware/shared/format_date_api.dart';
import 'package:primware/views/Home/order/order_funtions.dart';

void main() {
  // Los casos de Panamá se saltan en otras zonas; para correrlos:
  //   TZ=America/Panama flutter test test/order_date_test.dart
  final bool isUtcMinus5 = DateTime(2026, 12, 7, 21, 23).timeZoneOffset == const Duration(hours: -5);
  final Object panamaOnly = isUtcMinus5 ? false : 'Requiere TZ=America/Panama (UTC-5)';

  group('formatDateTimeForApi', () {
    test('en UTC-5, 20:34:38 local pasa a 01:34:38Z del día siguiente', () {
      expect(formatDateTimeForApi(DateTime(2026, 12, 7, 20, 34, 38)), '2026-12-08T01:34:38Z');
    }, skip: panamaOnly);

    test('en cualquier zona envía el mismo instante, sin milisegundos', () {
      final String sent = formatDateTimeForApi(DateTime(2026, 12, 7, 20, 34, 38, 999));
      expect(sent, matches(RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$')));
      expect(DateTime.parse(sent).isAtSameMomentAs(DateTime(2026, 12, 7, 20, 34, 38)), isTrue);
    });

    test('una fecha que ya está en UTC no se corre', () {
      expect(formatDateTimeForApi(DateTime.utc(2026, 12, 8, 1, 34, 38)), '2026-12-08T01:34:38Z');
    });
  });

  group('postInvoice', () {
    /// Ejecuta [postInvoice] con un servidor simulado y devuelve la petición enviada.
    Future<http.Request> send(WidgetTester tester, {int? orderId}) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      Token.auth = 'Bearer test';
      addTearDown(() => Token.auth = null);

      final List<http.Request> requests = [];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response('{"id": 1}', orderId == null ? 201 : 200);
      });
      final result = await http.runWithClient(
        () => postInvoice(
          cBPartnerID: 112,
          invoiceLines: const [],
          discounts: const [],
          payments: const [],
          context: context,
          docAction: 'DR',
          isRefund: false,
          salesRepID: 101,
          doctypeID: 135,
          orderId: orderId,
          priceListID: 1,
        ),
        () => client,
      );
      expect(result['success'], isTrue, reason: '$result');
      return requests.single;
    }

    testWidgets('al crear (POST) envía DateOrdered con la hora actual en UTC', (tester) async {
      final DateTime before = DateTime.now();
      final http.Request request = await send(tester);
      expect(request.method, 'POST');

      final String sent = jsonDecode(request.body)['DateOrdered'] as String;
      expect(sent, endsWith('Z'));
      expect(DateTime.parse(sent).difference(before).inSeconds.abs(), lessThan(5));
    });

    testWidgets('al actualizar (PUT) no envía DateOrdered', (tester) async {
      final http.Request request = await send(tester, orderId: 80006);
      expect(request.method, 'PUT');
      expect(jsonDecode(request.body) as Map, isNot(contains('DateOrdered')));
    });
  });
}
