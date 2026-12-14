import 'package:flutter_test/flutter_test.dart';
import 'package:primware/views/Home/report/close_cash_dates.dart';

void main() {
  // Dart usa la zona del proceso y no se puede cambiar dentro del test. Los casos de Panamá
  // se saltan en otras zonas; para correrlos:
  //   TZ=America/Panama flutter test test/close_cash_dates_test.dart
  final bool isUtcMinus5 = DateTime(2026, 12, 7, 21, 23).timeZoneOffset == const Duration(hours: -5);
  final Object panamaOnly = isUtcMinus5 ? false : 'Requiere TZ=America/Panama (UTC-5)';

  group('formatCloseCashDateForApi', () {
    test('en UTC-5, 21:23 local pasa a 02:23Z del día siguiente', () {
      expect(formatCloseCashDateForApi('2026-12-07 21:23:35'), '2026-12-08T02:23:35Z');
    }, skip: panamaOnly);

    test('en UTC-5, el formato sin segundos también se convierte', () {
      expect(formatCloseCashDateForApi('2026-12-07 21:23'), '2026-12-08T02:23:00Z');
    }, skip: panamaOnly);

    test('en cualquier zona envía en UTC el mismo instante que la hora local', () {
      final String sent = formatCloseCashDateForApi('2026-12-07 21:23:35');
      expect(sent, endsWith('Z'));
      expect(DateTime.parse(sent).isAtSameMomentAs(DateTime(2026, 12, 7, 21, 23, 35)), isTrue);
    });

    test('si la entrada ya trae Z, se envía igual', () {
      expect(formatCloseCashDateForApi('2026-12-08T02:23:35Z'), '2026-12-08T02:23:35Z');
    });

    test('vacío devuelve vacío', () {
      expect(formatCloseCashDateForApi('  '), '');
    });

    test('formato no soportado lanza FormatException', () {
      expect(() => formatCloseCashDateForApi('07/12/2026'), throwsFormatException);
    });
  });

  group('formatCloseCashDateUI', () {
    test('en UTC-5, 02:23Z se muestra como 21:23 del día anterior', () {
      expect(formatCloseCashDateUI('2026-12-08T02:23:35Z'), '07/12/2026 09:23 PM');
    }, skip: panamaOnly);

    test('en UTC-5, un desfase -05:00 se muestra tal cual', () {
      expect(formatCloseCashDateUI('2026-12-07T21:23:35-05:00'), '07/12/2026 09:23 PM');
    }, skip: panamaOnly);

    test('en cualquier zona, lo que se envía se muestra con la misma hora local', () {
      final String sent = formatCloseCashDateForApi('2026-12-07 21:23:35');
      expect(formatCloseCashDateUI(sent), '07/12/2026 09:23 PM');
    });

    test('vacío muestra ---', () {
      expect(formatCloseCashDateUI(''), '---');
    });

    test('texto inválido se devuelve igual', () {
      expect(formatCloseCashDateUI('sin fecha'), 'sin fecha');
    });
  });
}
